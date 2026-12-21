"""Rebuild the working brief from reviewable rows, without treating old claims as proof."""
from collections import Counter
import csv
from pathlib import Path

root=Path(__file__).resolve().parents[1]
src=root/'docs/master'
with (src/'WORK.tsv').open() as f:
    rows=list(csv.DictReader(f,delimiter='|'))
with (src/'EASTER_REGISTER.csv').open(encoding='utf-8-sig') as f:
    extras=list(csv.DictReader(f))
assert len(rows)==len({r['id'] for r in rows})
assert len(extras)==len({r['id'] for r in extras})
cat=['Режиссура и соответствие озвучке','Художественная реконструкция','Архитектура и пространство',
     'Модели и текстуры','Свет, атмосфера и цвет','Анимации','Живое окружение','Физика и контакты',
     'Переходы','Пасхалки','Интернет-эстетика и происхождение','Типографика и интерфейс',
     'Музыка и звук','Свободная прогулка','Авторская постановка','360° и VR',
     'Запись и экспорт','Производительность','Технические дефекты','Финальная полировка','Сюрреалистическое наполнение мира']
status={'open':('⬜ не начато',0),'partial':('🟨 частично',.4),'wip':('🔨 в работе',.15),
        'built':('🟦 ждёт приёмки',.7),'verified':('✅ проверено',1),
        'defect':('🔴 есть дефект',0),'blocked':('⛔ заблокировано',0),'obsolete':('⚪ заменено',0)}
h={r['id']:int(r['effort'])*{'P0':4,'P1':3,'P2':2,'P3':1}[r['priority']] for r in rows}
assert all(r['state'] in status and 1<=int(r['direction'])<=21 for r in rows)
def point(group):
    eligible=[r for r in group if r['state'] not in ('blocked','obsolete')]
    denom=sum(h[r['id']] for r in eligible)
    k=sum(h[r['id']]*status[r['state']][1] for r in eligible)
    return '—' if not denom else f'{k/denom:.0%}'
def linejoin(*x):
    return '| '+' | '.join(str(v).replace('|','∣').replace('\n',' ') for v in x)+' |'
c=Counter(r['state'] for r in rows)
e=Counter(r['legacy_status'] for r in extras)
core=len(rows)-c['obsolete']
header=['# MASTER_TODO · Прогулка по Википедии','',
        'Рабочая копия поверх Abyss. Текущий этап: объединённое развитие сюрреализма, мемов и живого окружения; прежние задачи сохранены.',
        '',
        f'- Основных задач: **{core}**, подтверждено **{c["verified"]}**, реализовано и ждёт приёмки **{c["built"]}**, частично **{c["partial"]}**, в работе **{c["wip"]}**, открыто **{c["open"]+c["defect"]}**, заблокировано **{c["blocked"]}**.',
        f'- Осталось реализовать хотя бы часть: **{c["partial"]+c["wip"]+c["open"]+c["defect"]}**; отдельно есть пункты приёмки и блокеры.',
        f'- Взвешенная готовность проверяемого ядра: **{point(rows)}**. Это оценка работы по реестру, не оценка художественного качества и не прогноз релиза.',
        f'- Дополнительно **{len(extras)}** отдельных записей отсылок. Прежняя отметка «готово» у {e["готово"]}, но это не доказательство видимости. Эти пункты не раздувают вес ядра.',
        '- Вес = приоритет × трудоёмкость 1–5. Проверено 100%, реализовано без приёмки 70%, частично 40%, в работе 15%, открыто 0%. Заблокированное и заменённое ведутся отдельно.',
        '',
        '**Ближайшие приоритеты:** непрерывный обзор критических стыков и повторной перемотки, оставшиеся сцены с заметными опорами/коллизиями, мотивировка галерей и крыш, общая проверка звуковых режимов. Производительность Windows отдельно от облачных замеров.',
        '',
        '### Источники и рабочие ограничения','',
        '- [Манифест](https://chatgpt.com/c/6b26c1fc-2ec8-83ed-80ad-75fbc3e73063?messageId=01e87feb-4463-54a8-aeff-944ca440de91), [первое ТЗ](https://chatgpt.com/library?file_id=libfile_bc31107c08548191ac88f680797c2028&account_id=personal), [ревизия Astra](https://chatgpt.com/library?file_id=libfile_50a75535d1e48191b2ab19bf62b98ac8&account_id=personal), [новое комплексное ТЗ](https://chatgpt.com/c/6b26c1fc-2ec8-83ed-80ad-75fbc3e73063?messageId=ff004d3c-72a1-509d-a756-b3e375ded720).',
        '- При конфликте: последние решения Тимы и манифест, затем старые идеи. Противоречащие улучшенным решениям пункты не восстанавливать. Никакой генеративной графики, полных рендеров без новой команды и промежуточных полных ZIP.',
        '- [Хронология итераций](NEXT.md), [поэпизодные наблюдения](docs/master/ART_SOUND_EVIDENCE.md), [навигация и экспорты](docs/master/NAV_EVIDENCE.md), [исходный перечень пасхалок](docs/master/EASTER_ASTRA.md), [поштучный реестр пасхалок](docs/master/EASTER_REGISTER.csv), [кадры автора](docs/master/LOCAL_FOOTAGE.md).',
        '- Вести записи в [WORK.tsv](docs/master/WORK.tsv), пересобрать этот файл запуском python tools/update_master_todo.py.',
        '',
        '### Готовность по локациям','',linejoin('Локация','Пункты','Взвешенно'),linejoin('---','---:','---:')]
for scene in sorted({r['scene'] for r in rows}):
    g=[r for r in rows if r['scene']==scene]
    header.append(linejoin(scene,len(g),point(g)))
header+=['','### Критическое незакрытое','','ID | Локация и время | Что мешает | Статус','---|---|---|---']
for r in rows:
    if r['priority']=='P0' and r['state'] not in ('verified','obsolete'):
        header.append(linejoin(r['id'],r['scene']+' · '+r['time'],r['task'],status[r['state']][0]))
for n,cname in enumerate(cat,1):
    g=[r for r in rows if int(r['direction'])==n]
    header+=['',f'## {n}. {cname} · {point(g)}','',
             linejoin('ID','Локация и время','Приоритет','Статус','Результат','Приёмка'),
             linejoin('---','---','---','---','---','---')]
    for r in g:
        header.append(linejoin(r['id'],r['scene']+' · '+r['time'],r['priority'],status[r['state']][0],r['task'],r['accept']))
(root/'MASTER_TODO.md').write_text('\n'.join(header)+'\n')
