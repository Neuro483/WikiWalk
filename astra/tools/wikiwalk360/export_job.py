"""One serial resumable 360 job, controlled by the WikiWalk export dialog."""
import argparse, contextlib, hashlib, json, math, os, re, shutil, struct, subprocess, sys, tempfile, time
from pathlib import Path

HERE = Path(__file__).resolve().parent
PROJECT = HERE.parent.parent
GOOGLE = HERE / "vendor/google_spatial_media"
PNG_HEADER = b"\x89PNG\r\n\x1a\n"
PNG_END = b"\x00\x00\x00\x00IEND\xaeB\x60\x82"

class ExportError(Exception): pass
class DependencyError(ExportError): pass
class Paused(Exception): pass
class Canceled(Exception): pass

def save(path, doc):
    data = json.dumps(doc, ensure_ascii=False, indent=2)
    temp = path.with_suffix(path.suffix + ".tmp")
    temp.write_text(data, encoding="utf-8")
    # FileAccess briefly holds a read handle on Windows. Retry only lock contention.
    for i in range(10):
        try:
            os.replace(temp, path)
            break
        except PermissionError:
            if i == 9: raise
            time.sleep(.025 * (i + 1))

def probe(path, count=False):
    cmd = ["ffprobe","-v","error","-show_streams","-show_format","-of","json"]
    if count: cmd += ["-count_frames"]
    p = subprocess.run(cmd + [str(path)], capture_output=True, check=True, encoding="utf-8", errors="replace")
    return json.loads(p.stdout)

def restore_segment(path, n, w, h, fps):
    try:
        stream = probe(path)["streams"][0]
        return (stream["codec_type"] == "video" and int(stream["width"])==w and int(stream["height"])==h
            and stream["avg_frame_rate"] == f"{fps}/1" and int(stream.get("nb_frames",0)) == n)
    except (OSError,ValueError,TypeError,KeyError,IndexError,subprocess.CalledProcessError):
        return False

def check_png(path,w,height):
    try:
        with path.open("rb") as f:
            h=f.read(24)
            if len(h)!=24 or h[:8]!=PNG_HEADER or h[12:16]!=b"IHDR" or struct.unpack(">II",h[16:24])!=(w,height):
                return False
            f.seek(-12,os.SEEK_END)
            return f.read(12)==PNG_END
    except OSError:
        return False

def project_digest():
    h=hashlib.sha256()
    for path in sorted(PROJECT.rglob("*")):
        rel=path.relative_to(PROJECT)
        if not path.is_file() or any(bit.startswith(".") or bit=="__pycache__" for bit in rel.parts):
            continue
        # Cached segments are valid only for the same rendering inputs.
        # An import option or a baked mesh can change pixels without editing
        # any script, while editor caches and docs must not invalidate jobs.
        if path.suffix.lower() not in (".gd",".gdshader",".tscn",".tres",".res",".godot",".uid",".import",
                ".json",".png",".jpg",".jpeg",".webp",".svg",".glb",".gltf",".bin",".raw",".colbin",".obj",
                ".wav",".stream",".ogg",".ttf",".otf",".translation",".py"):
            continue
        h.update(rel.as_posix().encode()); h.update(b"\0")
        with path.open("rb") as f:
            for chunk in iter(lambda:f.read(1024*1024),b""): h.update(chunk)
    return h.hexdigest()

@contextlib.contextmanager
def lock(path):
    # Process-owned advisory kernel lock; crash releases it (no stale PID file).
    with path.open("a+b") as f:
        f.seek(0,os.SEEK_END)
        if not f.tell(): f.write(b"0"); f.flush()
        f.seek(0)
        if os.name=="nt":
            import msvcrt
            try: msvcrt.locking(f.fileno(),msvcrt.LK_NBLCK,1)
            except OSError as e: raise ExportError("Этот экспорт уже выполняется.") from e
        else:
            import fcntl
            try: fcntl.flock(f,fcntl.LOCK_EX|fcntl.LOCK_NB)
            except OSError as e: raise ExportError("Этот экспорт уже выполняется.") from e
        yield

class Job:
    def __init__(self,status,config):
        self.statusfile=status
        self.config=config
        self.saved_at=time.monotonic()
        self.render_total=0
        self.render_seconds=0.
        self.started=time.monotonic()
        self.eta=None
        self.job=None
        self.codec=None
    def status(self,stage,caption,done=0,total=1,force=False,**add):
        if not force and time.monotonic()-self.saved_at < .28: return
        self.saved_at=time.monotonic()
        save(self.statusfile,dict(stage=stage,message=caption,done=done,total=total,elapsed=round(time.monotonic()-self.started,1),
            eta=self.eta, encoder=self.codec, folder=str(self.job or ""),**add))
    def control(self):
        ctrl=self.statusfile.with_suffix(".control")
        if not ctrl.exists(): return
        cmd=ctrl.read_text(encoding="utf-8").strip()
        if cmd=="cancel": raise Canceled()
        if cmd=="pause": raise Paused()
    def run(self, cmd, stage, caption, done=0, total=1, sample_capture=False, cwd=None):
        self.status(stage,caption,done,total,force=True)
        started=time.monotonic()
        rendered=0
        game_error=False
        with (self.job/"export.log").open("a",encoding="utf-8") as log:
            log.write("\n" + repr([str(i) for i in cmd]) + "\n"); log.flush()
            with subprocess.Popen(cmd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,bufsize=1,
                                  encoding="utf-8",errors="replace",cwd=cwd) as p:
                for line in p.stdout:
                    log.write(line); log.flush()
                    if (sample_capture or stage=="audio") and line.startswith(("SCRIPT ERROR:", "ERROR:")):
                        game_error=True
                    if sample_capture and re.match(r"^360\s+[-\d.]+\s+",line):
                        rendered+=1
                        spent=time.monotonic()-started
                        avg=(self.render_seconds+spent)/max(1,self.render_total+rendered)
                        self.eta=round(avg*max(0,total-done-rendered))
                        self.status(stage,caption,done+rendered,total)
                    elif line.startswith("out_time_ms="):
                        self.status(stage,caption,done,total)
                rc=p.wait()
        if rc==75:self.control()
        if rc!=0: raise ExportError(f"{caption}: код {rc}. См. export.log.")
        if game_error: raise ExportError("Godot сообщил об ошибке сцены. Запись не принята; проверь импорт ресурсов и журнал в папке записи.")
        if sample_capture:
            self.render_seconds+=time.monotonic()-started
            self.render_total+=rendered
    def setup(self):
        c=self.config
        w=int(c.get("width",3840)); fps=int(c.get("fps",30))
        test=c.get("mode")=="test"
        projection=c.get("projection","sphere")
        if projection not in ("flat","sphere"):raise ExportError("Неизвестный формат записи.")
        flat=projection=="flat"
        if c.get("mode") not in ("test","range","full"): raise ExportError("Неизвестный режим.")
        if test: w=640 if flat else 768
        h=w*9//16 if flat else w//2
        if w not in ((640,1280,1920,2560,3840) if flat else (512,768,1920,3840,5760,7680)) or fps not in (30,60): raise ExportError("Неподдерживаемое разрешение или FPS.")
        length=float(json.loads((PROJECT/"timeline.json").read_text(encoding="utf-8"))["duration_ms"])/1000.
        begin=float(c.get("start",0)); end=float(c.get("end",length))
        if c["mode"]=="full": begin,end=0.,length
        if test: end=min(begin+10.,length)
        if not math.isfinite(begin) or not math.isfinite(end) or not 0<=begin<end<=length+.001:
            raise ExportError("Проверь диапазон внутри сценария.")
        first=round(begin*fps)
        last=min(math.ceil(min(end,length)*fps - 1e-8),math.ceil(length*fps - 1e-8))
        if first>=last: raise ExportError("В выбранном диапазоне нет законченного кадра.")
        quality=str(c.get("quality","high"))
        if quality not in ("draft","high","master"): raise ExportError("Проверь уровень качества.")
        use_gpu=c.get("encoder")=="auto"
        out=Path(c.get("output") or ".").expanduser().resolve()
        if not out.is_dir() or out==PROJECT or PROJECT in out.parents: raise ExportError("Выбери существующую папку вне проекта.")
        ffdir=c.get("ffbin","").strip()
        candidates=[PROJECT/"tools/bin", HERE/"bin", Path(c["godot"]).resolve().parent]
        if os.name=="nt":
            local=os.environ.get("LOCALAPPDATA")
            if local:
                win=Path(local)/"Microsoft/WinGet"
                candidates.insert(0,win/"Links")
                candidates.extend(sorted((win/"Packages").glob("Gyan.FFmpeg_*/ffmpeg-*/bin"),reverse=True))
        if ffdir:
            if not Path(ffdir).is_dir(): raise ExportError("Выбранная папка FFmpeg недоступна.")
            candidates.insert(0,Path(ffdir).resolve())
        os.environ["PATH"]=os.pathsep.join([str(p) for p in candidates if p.is_dir()]+[os.environ.get("PATH","")])
        missing=[x for x in ("ffmpeg","ffprobe") if not shutil.which(x)]
        if missing: raise DependencyError("Для записи не установлен FFmpeg. Нажми «Подготовить запись».")
        if not flat and not (GOOGLE/"spatialmedia/__main__.py").is_file(): raise ExportError("Не хватает поставляемой библиотеки Google Spatial Media.")
        godot=Path(c["godot"]).resolve()
        if os.name=="nt" and not godot.stem.endswith("_console"):
            console=godot.with_name(godot.stem+"_console.exe")
            if console.is_file(): godot=console
        if not godot.is_file(): raise ExportError("Не найден редактор Godot. Укажи его .exe.")
        if not (PROJECT/"project.godot").is_file():raise ExportError("Открой распакованный проект в Godot, не экспортированный игровой EXE.")
        self.status("prepare","Проверяю проект и зависимости…",force=True)
        requested_span=int(c.get("segment_seconds",6))
        if not 1<=requested_span<=20 or (requested_span<3 and not test): raise ExportError("Неверная длина сегмента.")
        chunk=(requested_span * fps) if not test else 5*fps
        settings=dict(version=2,project=project_digest(),mode=c["mode"],projection=projection,width=w,height=h,fps=fps,first=first,last=last,
                      segment_frames=chunk,quality=quality,gpu=use_gpu,sphere_foley=not flat and bool(c.get("sphere_foley",True)))
        suffix=hashlib.sha256(json.dumps(settings,sort_keys=True).encode()).hexdigest()[:14]
        self.job=out/f"WikiWalk360-{suffix}"
        self.job.mkdir(exist_ok=True)
        return settings, godot, length
    def encoder(self, s):
        n=s["width"]; h=s["height"]; fps=s["fps"]
        if s["gpu"]:
            gpu=subprocess.run(["ffmpeg","-v","error","-nostdin","-f","lavfi","-i",
                     f"color=black:s={n}x{h}:r={fps}","-frames:v","1","-c:v","hevc_nvenc",
                     "-preset","p5","-pix_fmt","yuv420p","-f","null","-"],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
            if gpu.returncode==0: return "hevc_nvenc"
        return "libx264"
    def export(self):
        s,godot,length=self.setup()
        audio_driver=["--audio-driver","Dummy"] # Silent device; AudioEffectRecord still writes the mixed PCM.
        control="--control="+str(self.statusfile.with_suffix(".control"))
        with lock(self.job/"job.lock"):
            self.control()
            manifest=self.job/"job.json"
            if manifest.exists():
                recorded=json.loads(manifest.read_text(encoding="utf-8"))
                if recorded.get("settings")!=s: raise ExportError("Папка занята несовместимым экспортом.")
                self.codec=recorded["encoder"]
            else:
                self.codec=self.encoder(s)
                save(manifest,{"settings":s,"encoder":self.codec})
            w=s["width"]; h=s["height"]; fps=s["fps"]; first=s["first"]; last=s["last"]
            flat=s["projection"]=="flat"
            frames=last-first
            movie=self.job/("WikiWalk-Film.mp4" if flat else "WikiWalk-YouTube-360.mp4")
            verified=self.job/"verified.json"
            if movie.exists():
                if not verified.exists(): raise ExportError("Здесь есть неподтверждённый MP4; сохранение поверх него запрещено.")
                self.verify(movie,s,False)
                self.status("done","Экспорт проверен.",frames,frames,force=True,output=str(movie)); return
            self.control()
            segments=self.job/"segments"; segments.mkdir(exist_ok=True)
            quality={"draft":24,"high":18,"master":14}[s["quality"]]
            enc=["-c:v",self.codec,"-preset","veryfast","-crf",str(quality),"-threads","4"] if self.codec=="libx264" else [
                   "-c:v",self.codec,"-preset","p5","-rc","vbr","-cq",str(quality),"-b:v","0","-tag:v","hvc1"]
            opts=["-pix_fmt","yuv420p","-colorspace","bt709","-color_trc","bt709","-color_primaries","bt709"]
            # PNGs are kept only during one segment. A stopped/failed segment is repeated; completed segments stay.
            chosen=[]
            for i,left in enumerate(range(first,last,s["segment_frames"])):
                self.control()
                right=min(left+s["segment_frames"],last)
                chunk=right-left
                target=segments/f"part_{i:05}.mp4"
                chosen.append(target)
                if target.exists():
                    if not restore_segment(target,chunk,w,h,fps):
                        raise ExportError(f"Сегмент {target.name} повреждён; перемести этот файл и возобнови.")
                    continue
                need=int(w*h*3.04)*chunk + 128*1024*1024
                if shutil.disk_usage(self.job).free < need:
                    raise ExportError("Мало места даже для безопасного хранения текущего сегмента.")
                with tempfile.TemporaryDirectory(prefix="frame_work_",dir=self.job) as temp:
                    tmp=Path(temp)
                    name="Запись кадров"
                    end_guard=(right-.25)/fps
                    argv=[str(godot),"--path",str(PROJECT),"--resolution","640x360","--audio-driver","Dummy",
                          "--script","res://tools/wikiwalk360/capture_360.gd","--",f"--out={tmp}",f"--size={w}",
                          f"--range={left/fps:.12f},{end_guard:.12f}",f"--fps={fps}","--upright=1",f"--projection={s['projection']}",control]
                    self.run(argv,"capture",name,left-first,frames,True)
                    if len(list(tmp.glob("frame_*.png")))!=chunk or not all(check_png(tmp/f"frame_{j:06}.png",w,h) for j in range(chunk)):
                        raise ExportError("Пропуск, повреждение или неверный размер кадров в сегменте.")
                    intermediate=tmp/"segment.mp4"
                    self.run(["ffmpeg","-v","error","-nostdin","-n","-framerate",str(fps),"-i",str(tmp/"frame_%06d.png"),
                              "-an","-vf","scale=out_color_matrix=bt709","-frames:v",str(chunk),*enc,*opts,str(intermediate)],"encode","Сохраняю записанную часть",right-first,frames)
                    if not restore_segment(intermediate,chunk,w,h,fps):raise ExportError("Сегмент не прошёл проверку формата и числа кадров.")
                    os.replace(intermediate,target)
            self.control()
            wav=self.job/"Master.wav"
            if not wav.exists():
                with tempfile.TemporaryDirectory(prefix="audio_work_",dir=self.job) as temp:
                    aud=Path(temp)/"mix.wav"
                    args=[str(godot),"--path",str(PROJECT),"--resolution","640x360",*audio_driver,
                          "--script","res://tools/wikiwalk360/record_wikiwalk_mix.gd","--",str(aud),
                          f"{first/fps:.12f}",f"{min(last/fps,length):.12f}",control]
                    if s["sphere_foley"]: args+=["--catacomb-sphere-audio","--astra-foley"]
                    self.eta=None
                    self.run(args,"audio","Запись звука",frames,frames)
                    stream=probe(aud)["streams"][0]
                    if stream.get("channels")!=2: raise ExportError("Godot не записал стереодорожку.")
                    os.replace(aud,wav)
            self.control()
            estimated_result=sum(p.stat().st_size for p in chosen)+wav.stat().st_size
            if shutil.disk_usage(self.job).free < estimated_result*3 + 128*1024*1024:
                raise ExportError("Не хватает места для безопасной сборки итогового MP4.")
            with tempfile.TemporaryDirectory(prefix="mux_work_",dir=self.job) as temp:
                tmp=Path(temp)
                list_file=tmp/"concat.txt"
                # Portable ffconcat paths: stage validated chunks with simple safe filenames and hard links.
                lines=["ffconcat version 1.0"]
                for i,path in enumerate(chosen):
                    local=tmp/f"part_{i:05}.mp4"
                    try:os.link(path,local)
                    except OSError:shutil.copyfile(path,local)
                    lines.append("file '"+local.name+"'")
                list_file.write_text("\n".join(lines)+"\n",encoding="ascii")
                mux_flags=["--flat"] if flat else ["--google",str(GOOGLE)]
                self.run([sys.executable,str(HERE/"mux_360.py"),str(list_file),str(wav),str(tmp/"sphere.mp4"),
                          "--encoded","--fps",str(fps),"--video-frames",str(frames),*mux_flags],
                          "mux","Собираю готовое видео",frames,frames)
                self.control()
                self.verify(tmp/"sphere.mp4",s,True)
                self.control()
                save(verified,dict(frames=frames,fps=fps,width=w,height=h,sound="stereo",projection=("flat" if flat else "equirectangular"),encoder=self.codec))
                os.replace(tmp/"sphere.mp4",movie)
            self.status("done","Экспорт проверен.",frames,frames,force=True,output=str(movie))
    def verify(self,path,s,decode):
        meta=probe(path)
        streams=meta["streams"]
        video=next(x for x in streams if x.get("codec_type")=="video")
        audio=next(x for x in streams if x.get("codec_type")=="audio")
        n=s["last"]-s["first"]
        if not restore_segment(path,n,s["width"],s["height"],s["fps"]):raise ExportError("Итоговый видеопоток не соответствует заданию.")
        if audio.get("channels")!=2 or abs(float(audio["duration"])-n/s["fps"])>max(.055,1/s["fps"]):
            raise ExportError("В итоговом MP4 неприемлемое расхождение AV или отсутствует стерео.")
        spherical=any(z.get("side_data_type")=="Spherical Mapping" and z.get("projection")=="equirectangular" for z in video.get("side_data_list",[]))
        if spherical != (s["projection"]=="sphere"):
            raise ExportError("Сферические метаданные не соответствуют выбранному формату.")
        if decode:self.run(["ffmpeg","-v","error","-xerror","-nostdin","-threads","4","-i",str(path),"-f","null","-"],
                           "verify","Проверяю декодирование готового файла",n,n)

def main():
    p=argparse.ArgumentParser()
    p.add_argument("--config",required=True,type=Path)
    p.add_argument("--status",required=True,type=Path)
    a=p.parse_args()
    job=Job(a.status,json.loads(a.config.read_text(encoding="utf-8")))
    try:
        job.export()
    except Paused:
        job.status("paused","Пауза. Нажми «Начать запись», чтобы продолжить.",force=True)
    except Canceled:
        job.status("canceled","Запись остановлена. Записанная часть сохранена.",force=True)
    except DependencyError as e:
        job.status("dependency",str(e),force=True);return 1
    except (ExportError,OSError,ValueError,TypeError,KeyError,IndexError,StopIteration,subprocess.CalledProcessError) as e:
        job.status("error",str(e),force=True);return 1
    return 0
if __name__=="__main__":sys.exit(main())
