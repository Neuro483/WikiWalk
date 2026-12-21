#include <embree4/rtcore.h>
#include <cmath>
#include <algorithm>
#include <array>
#include <vector>
#include <cstring>
using namespace std;
struct V{
 float x,y,z;
 V operator+(V a) const{return {x+a.x,y+a.y,z+a.z};}
 V operator-(V a) const{return {x-a.x,y-a.y,z-a.z};}
 V operator*(float a) const{return {x*a,y*a,z*a};}
 V operator*(V a)const{return{x*a.x,y*a.y,z*a.z};}
 float dot(V a)const{return x*a.x+y*a.y+z*a.z;}
 float len()const{return sqrtf(dot(*this));}
 V unit()const{return *this*(1.f/max(.000001f,len()));}
 V cross(V b)const{return {y*b.z-z*b.y,z*b.x-x*b.z,x*b.y-y*b.x};}
};
struct Tri {float k; V p[3];};
struct Light{V p,c;float radius;};
bool clear(RTCScene sc,V p,V dir,float far){
 RTCRay ray={}; ray.org_x=p.x;ray.org_y=p.y;ray.org_z=p.z;
 ray.dir_x=dir.x;ray.dir_y=dir.y;ray.dir_z=dir.z;
 ray.tnear=.008f;ray.tfar=far;ray.mask=~0u;
 rtcOccluded1(sc,&ray);return ray.tfar>=0;
}
extern "C" void paint(Tri* geom,int n,Tri* mesh,int count,V* params,Light* lamps,int lights,unsigned char* out){
 auto device=rtcNewDevice("threads=5");
 auto scene=rtcNewScene(device);
 auto g=rtcNewGeometry(device,RTC_GEOMETRY_TYPE_TRIANGLE);
 V* v=(V*)rtcSetNewGeometryBuffer(g,RTC_BUFFER_TYPE_VERTEX,0,RTC_FORMAT_FLOAT3,12,n*3);
 int* ids=(int*)rtcSetNewGeometryBuffer(g,RTC_BUFFER_TYPE_INDEX,0,RTC_FORMAT_UINT3,12,n);
 for(int i=0;i<n;i++)for(int j=0;j<3;j++){v[3*i+j]=geom[i].p[j];ids[3*i+j]=3*i+j;}
 rtcCommitGeometry(g);rtcAttachGeometry(scene,g);rtcReleaseGeometry(g);rtcCommitScene(scene);
 V sun=params[0].unit(),key=params[1],ambient=params[2],bounce=params[3];
 V rays[18];
 for(int i=0;i<18;i++){
  float t=i*2.399963f,h=(i+.5f)/9-1,r=sqrtf(1-h*h);
  rays[i]={r*cosf(t),h,r*sinf(t)};
 }
 #pragma omp parallel for schedule(dynamic,128) num_threads(6)
 for(int i=0;i<count;i++){
  auto &tri=mesh[i];int k=tri.k;
  V a=tri.p[0],b=tri.p[1],c=tri.p[2],m=(a+b+c)*(1.f/3);
  V normal=(c-a).cross(b-a).unit();
  for(int j=0;j<3;j++)for(int side=0;side<2;side++){
   V q=tri.p[j],N=normal*(side?-1:1);
   V p=q+(m-q).unit()*.036f+N*.052f;
   V base=params[4+k],C=base;
   if(k<9||k>=12){
    float ao=0,ws=0;
    for(V r:rays){
     float w=N.dot(r);if(w<=0)continue;
     ws+=w; if(clear(scene,p,r,2.4))ao+=w;
    }
    ao=ao/max(.01f,ws);
    float sky=.26f+.74f*max(0.f,N.y);
    float d=max(.0f,sun.dot(N));
    float vis=0;
    if(d>.001 && key.x>.001){
     for(V shift:{V{0,0,0},V{.036f,0,-.015f},V{-.036f,.013f,.02f}})
      if(clear(scene,p,sun+shift,125))vis+=1.f/3;
    }
    float down=.5f-.5f*N.y;
    V E=(ambient*(.65f+.35f*sky)+bounce*down)*(.44f+.56f*ao)+key*(d*vis);
    for(int l=0;l<lights;l++){
     V D=lamps[l].p-p;float r=D.len(),t=1-r/lamps[l].radius;
     if(t<=0||r<.01f)continue;
     D=D*(1.f/r);
     float w=N.dot(D); if(w<=-.12f)continue;
     float f=t*t*(.24f+.76f*max(w,0.f));
     if(!clear(scene,p,D,r-.23f))f*=.065f;
     E=E+lamps[l].c*f;
    }
    C=base*E;
    if(k==4||k==7||k==8)C=C+base*.32f;
    if(k>=13)C=C+base*.09f;
    if(k==14||k==21)C=C+base*.11f;
    if(k==22||k==23)C=C+base*V{.33,.18,.11};
    if(k==12)C=C+V{.035f,.055f,.08f};
   }
   auto enc=[](float x){if(x>.72f)x=.72f+.28f*(1.f-expf(-3.57f*(x-.72f)));return (unsigned char)roundf(roundf(min(1.f,max(0.f,x))*31)*255/31);};
   auto px=out+8*(3*i+j)+4*side;px[0]=enc(C.x);px[1]=enc(C.y);px[2]=enc(C.z);px[3]=255;
  }
 }
 rtcReleaseScene(scene);rtcReleaseDevice(device);
}
