import subprocess,re,time,sys,io,base64
from PIL import Image
APP='com.abdelrahmannazeh.betweenprayers'
def sh(*a): return subprocess.run(['adb','shell',*a],capture_output=True,text=True).stdout
def dump():
    for _ in range(4):
        sh('rm','-f','/sdcard/u.xml'); sh('uiautomator','dump','/sdcard/u.xml'); x=sh('cat','/sdcard/u.xml')
        if '<node' in x: return x
        time.sleep(1)
    return ''
def nodes():
    out=[]
    for n in re.findall(r'<node [^>]*>',dump()):
        g=lambda k:(re.search(k+'="([^"]*)"',n) or [0,''])[1]
        b=list(map(int,re.findall(r'\d+',g('bounds'))))
        out.append((g('text')+' '+g('content-desc')+' '+g('hint'),g('class'),b))
    return out
i=0
def shot(name):
    global i; i+=1
    p=subprocess.run(['adb','exec-out','screencap','-p'],capture_output=True).stdout
    try:
        im=Image.open(io.BytesIO(p)).convert('RGB'); im.thumbnail((360,800)); f=io.BytesIO(); im.save(f,'JPEG',quality=60)
        print(f'IMG {i:02d}_{name} '+base64.b64encode(f.getvalue()).decode(),flush=True)
    except Exception as e: print('shot failed',e)
def alive(w):
    p=sh('pidof',APP).strip(); print('ALIVE' if p else 'DEAD',w,flush=True); return p
def tap(t,cls=None,wait=2,opt=False):
    for _ in range(3):
        ns=nodes()
        for txt,c,b in ns:
            if (cls and c.endswith(cls)) or (not cls and re.search(t,txt,re.I)):
                sh('input','tap',str((b[0]+b[2])//2),str((b[1]+b[3])//2)); time.sleep(wait); alive(t); return True
        if opt: return False
        time.sleep(1.5)
    print('NOTFOUND',t,[n[0][:50] for n in ns if n[0].strip()],flush=True); shot('notfound'); return False
def allow():
    for _ in range(3):
        if not tap(r'^(Allow|While using the app|Only this time)\s*$',opt=True): break

def notes():
    return sh('dumpsys','notification','--noredact')
def swipe_up(): sh('input','swipe','540','1700','540','700','400'); time.sleep(1)
def front(): sh('monkey','-p',APP,'-c','android.intent.category.LAUNCHER','1')
def audio(w):
    a=sh('dumpsys','audio'); print('AUDIO',w,[l.strip()[:220] for l in a.splitlines() if 'AudioPlaybackConfiguration' in l and 'started' in l][:6],flush=True)

def texts(w):
    t=[n[0].strip()[:90].replace('\n',' / ') for n in nodes() if n[0].strip()]; print('TEXT',w,t,flush=True); return t
def install():
    subprocess.run(['adb','install',sys.argv[1]]); front(); time.sleep(20); alive('launch')
def you(w):
    tap(r'^\s*حسابي(\s|$)',wait=3); shot('you_'+w); return texts('you '+w)
def back(): sh('input','keyevent','4'); time.sleep(2)

PART=sys.argv[2]
def check(name,ok,extra=''): print('CHECK','ok  ' if ok else 'FAIL',name,str(extra)[:300],flush=True)
def deny():
    for _ in range(3):
        if not tap(r'^(Don.t allow|Don’t allow|Deny)\s*$',opt=True): break
def alarms():
    a=sh('dumpsys','alarm'); i=a.find('Pending alarm batches'); 
    return len(re.findall(r'(?:RTC_WAKEUP|RTC|ELAPSED_WAKEUP|ELAPSED) #\d+: Alarm\{[^}]*'+re.escape(APP),a))
def onboard(perm):
    tap('المتابعة كضيف',wait=8)
    tap('',cls='EditText'); sh('input','text','Nazeeh'); time.sleep(1); sh('input','keyevent','111'); time.sleep(1)
    tap('متابعة'); tap('مهندس برمجيات'); tap('متابعة'); shot('hours')
    tap('متابعة'); shot('city')
    tap('اختر مدينة',wait=3); tap('',cls='EditText',opt=True); shot('cities')
    sh('input','keyevent','111'); time.sleep(1)
    tap('^ ?القاهرة',wait=3)
    tap('متابعة'); tap('تخطي|متابعة')
    tap('ابنِ يومي',wait=8); perm(); time.sleep(12)
def tabs():
    for t in ['القرآن','العادات','التقدّم','حسابي','اليوم']:
        if tap(r'^\s*('+t+r')(\s|$)',wait=4,opt=True): shot(t.split('|')[0]); texts(t)
def crash(): 
    c=sh('logcat','-d','-b','crash'); check('no crash',APP not in c,c[-1500:])
    print('FLUTTER',[l[:200] for l in sh('logcat','-d').splitlines() if ' flutter ' in l][-15:])
sh('logcat','-c')
if PART=='denied':
    # no internet at all, and every permission refused
    sh('cmd','connectivity','airplane-mode','enable'); sh('svc','wifi','disable'); sh('svc','data','disable'); time.sleep(4)
    install(); shot('auth'); onboard(deny); shot('today'); texts('today'); tabs()
    tap(r'^\s*القرآن\s*$',wait=5); tap('افتح المصحف',wait=6); shot('mushaf_offline')
    back(); back(); front(); time.sleep(4); texts('after back')
    tap(r'^\s*حسابي(\s|$)',wait=3); tap('الإشعارات',wait=3); shot('notif_denied'); texts('notif')
    back(); sh('am','force-stop',APP); front(); time.sleep(10); shot('reopen_offline'); texts('reopen'); crash()
if PART=='alarms':
    install(); onboard(allow); shot('today'); time.sleep(10)
    n=alarms(); check('30 days of alarms',n>250,n)
    t=sh('am','start','-W','-S','-n',APP+'/com.example.productive_muslim.MainActivity'); print('CHECK start',re.findall(r'TotalTime: \d+',t)); time.sleep(20)
    check('same after reopening',abs(alarms()-n)<=2,alarms())
    sh('am','force-stop',APP); time.sleep(3); print('CHECK after force stop',alarms()); front(); time.sleep(25); check('back after force stop',abs(alarms()-n)<=2,alarms())
    subprocess.run(['adb','reboot']); subprocess.run(['adb','wait-for-device'])
    while sh('getprop','sys.boot_completed').strip()!='1': time.sleep(3)
    time.sleep(45); sh('input','keyevent','82'); check('back after reboot',abs(alarms()-n)<=2,alarms())
    subprocess.run(['adb','root']); time.sleep(4); sh('settings','put','global','auto_time','0')
    at=[int(x) for x in re.findall(re.escape(APP)+r'.*?origWhen[= ](\d{12,})',sh('dumpsys','alarm'),re.S)]
    now=int(sh('date','+%s000')); print('CHECK alarm times',len(at),sorted(at)[:4],now)
    a=sh('dumpsys','alarm'); i=a.find(APP+'/'); print('CHECK raw',a[max(0,i-500):i+900].replace('\n','|'))
    # jump to just before tomorrow's Dhuhr with the app closed
    d=sh('date','-d','@'+str(now//1000+86400),'+%m%d').strip(); sh('date',d+'0954'+'2027.00'); sh('am','broadcast','-a','android.intent.action.TIME_SET'); print('CHECK clock',sh('date').strip(),sh('getprop','persist.sys.timezone').strip())
    for k in range(18):
        time.sleep(30)
        x=[l.strip()[:120] for l in notes().splitlines() if 'android.title' in l]; 
        if k%4==0: print('TEXT',sh('date').strip(),x,flush=True)
        if any('(الظهر)' in y for y in x): audio('adhan'); break
    check('adhan notice with the app closed',any('(الظهر)' in y for y in x),x[-3:]); shot('adhan'); crash()
def titles(): return [l.strip()[:120] for l in notes().splitlines() if 'android.title' in l]
if PART=='off':
    # the phone is off from two days ago until now
    subprocess.run(['adb','root']); time.sleep(4); sh('settings','put','global','auto_time','0')
    real=int(sh('date','+%s')); sh('date','@'+str(real-2*86400)); sh('am','broadcast','-a','android.intent.action.TIME_SET'); print('CHECK set back',sh('date').strip())
    install(); onboard(allow); time.sleep(10); n=alarms(); print('CHECK alarms',n,titles())
    subprocess.run(['adb','reboot']); subprocess.run(['adb','wait-for-device'])
    while sh('getprop','sys.boot_completed').strip()!='1': time.sleep(3)
    time.sleep(60); print('CHECK clock after',sh('date').strip()); t=titles()
    prayers=[x for x in t if re.search('الفجر|الظهر|العصر|المغرب|العشاء',x)]
    check('no missed adhan after start',not prayers,t); m=alarms(); check('the rest are set',200<m<n,(n,m))
    subprocess.run(['adb','root']); time.sleep(4); sh('settings','put','global','auto_time','0')
    d=sh('date','-d','@'+str(real+86400),'+%m%d').strip(); sh('date',d+'0958'+'2027.30'); sh('am','broadcast','-a','android.intent.action.TIME_SET')
    for k in range(40):
        time.sleep(5); a=sh('dumpsys','audio')
        live=[l.strip()[:200] for l in a.splitlines() if 'state:started' in l]
        if live or k%8==0 or k>17: print('AUDIO',sh('date').strip(),live[:3],flush=True)
    print('EVENTS',*[l[:330] for l in sh('logcat','-d','-b','events').splitlines() if re.search('notification_(enqueue|alert|cancel)',l)][-45:],sep='\nEV ',flush=True)
    print(*['SND '+l[:220] for l in sh('logcat','-d').splitlines() if re.search('NotificationPlayer|RingtonePlayer|MediaPlayer|MediaFocus',l)][-30:],sep='\n',flush=True)
    check('dhuhr adhan',any('(الظهر)' in y for y in titles())); shot('adhan'); crash()
def clock(d,tz=None):
    if tz: sh('service','call','alarm','3','s16',tz)
    sh('date',d); sh('am','broadcast','-a','android.intent.action.TIME_SET'); time.sleep(2)
def full(name):
    sh('am','broadcast','-a','com.android.systemui.demo','-e','command','enter')
    for c in (['battery','-e','level','100','-e','plugged','false'],['network','-e','wifi','show','-e','level','4'],['notifications','-e','visible','false']): sh('am','broadcast','-a','com.android.systemui.demo','-e','command',*c)
    time.sleep(1); p=subprocess.run(['adb','exec-out','screencap','-p'],capture_output=True).stdout
    im=Image.open(io.BytesIO(p)).convert('RGB'); f=io.BytesIO(); im.save(f,'JPEG',quality=93); b=base64.b64encode(f.getvalue()).decode()
    for k in range(0,len(b),60000): print('BIG',name,k//60000,b[k:k+60000],flush=True)
    shot(name)
if PART.startswith('shots'):
    L=PART[-2:]; ar=L=='ar'
    subprocess.run(['adb','root']); time.sleep(4); sh('settings','put','global','auto_time','0'); sh('settings','put','global','sysui_demo_allowed','1')
    sh('wm','size','1080x2160'); sh('wm','density','440'); clock('011016202027.00','Africa/Cairo'); print('CHECK clock',sh('date'))
    install()
    if not ar: tap('^ ?English',wait=3)
    def w(a,e): return a if ar else e
    tap(w('المتابعة كضيف','Continue as guest'),wait=8); texts('1')
    tap('',cls='EditText'); sh('input','text',w('Omar','Omar')); time.sleep(1); sh('input','keyevent','111'); time.sleep(1)
    tap(w('متابعة','Continue')); tap(w('مهندس برمجيات','Software')); tap(w('متابعة','Continue')); tap(w('متابعة','Continue'))
    tap(w('اختر مدينة','choose a city'),wait=3); tap(w('^ ?القاهرة','^ ?Cairo'),wait=3)
    tap(w('متابعة','Continue')); tap(w('تخطي|متابعة','Skip|Continue')); tap(w('ابنِ يومي','Build my day'),wait=8); allow(); time.sleep(12)
    texts('today'); full('today_'+L)
    import math
    def emu(*a): return subprocess.run(['adb','emu',*a],capture_output=True,text=True).stdout.strip()
    def point(h,k=1):
        m=math.radians(h-5.0); v=(-30.7*math.sin(m)*k,30.7*math.cos(m)*k,-32.0*k)
        print('EMU',emu('sensor','set','acceleration','0:9.81:0'.replace('0:9.81:0','0:0:9.81')),emu('sensor','set','magnetic-field','%.2f:%.2f:%.2f'%v),emu('sensor','get','magnetic-field'),flush=True)
    sh('pm','grant',APP,'android.permission.ACCESS_COARSE_LOCATION'); print('GEO',emu('geo','fix','31.2357','30.0444')); point(100); time.sleep(3)
    print('SENS',[l.strip()[:120] for l in sh('dumpsys','sensorservice').splitlines() if re.search('agnet|otation',l)][:12])
    tap(w('^ *القبلة','^ *Qibla'),wait=25); full('qibla100_'+L); texts('qibla 100')
    point(136); time.sleep(25); full('qibla136_'+L); texts('qibla 136')
    print('LOC',[l.strip()[:200] for l in sh('dumpsys','location').splitlines() if re.search('last location|last coarse|enabled|betweenprayers',l)][:25])
    if PART.endswith('en'):
        tap('Use where I am now',wait=20,opt=True); texts('use here'); shot('use_here')
    point(136,2.2); time.sleep(15); shot('magnet'); texts('magnet')
    point(300); time.sleep(40); shot('q300'); texts('qibla 300')
    swipe_up(); shot('qdown'); sh('input','keyevent','4'); time.sleep(2)
    print('SENS off',[l.strip()[:140] for l in sh('dumpsys','sensorservice').splitlines() if APP in l][:4])
    print('GEO',emu('geo','fix','-0.1278','51.5074')); time.sleep(5); tap(w('^ *القبلة','^ *Qibla'),wait=20); shot('london'); texts('london'); crash(); sys.exit()
    tap(w('^ *العادات','^ *Habits'),wait=4); 
    for p in (['الفجر','الظهر','العصر'] if ar else ['Fajr','Dhuhr','Asr']): tap('^ *'+p,wait=1)
    texts('habits'); full('habits_'+L)
    tap(w('^ *القرآن *$','^ *Quran *$'),wait=5); full('quran_'+L); tap(w('افتح المصحف','Open the mushaf'),wait=6)
    W,H=1080,2160
    for _ in range(2): sh('input','swipe','216','1000','918','1000','220'); time.sleep(1.5)
    time.sleep(3); full('mushaf_'+L); texts('mushaf')
    ns=[n for n in nodes() if re.search('[\u064b-\u0652]',n[0]) and n[2][3]-n[2][1]>30]
    if ns:
        b=ns[len(ns)//2][2]; x,y=str((b[0]+b[2])//2),str((b[1]+b[3])//2); sh('input','swipe',x,y,x,y,'900'); time.sleep(2); full('select_'+L); texts('select')
        tap(w('التفسير','Tafsir'),wait=5); full('tafsir_'+L)
    sh('input','keyevent','4'); time.sleep(1); sh('input','keyevent','4'); time.sleep(1); sh('input','keyevent','4'); time.sleep(2)
    sh('am','force-stop',APP); clock('021916002027.00'); front(); time.sleep(15); shot('feb'); texts('feb')
    tap(w('^ *حسابي','^ *You'),wait=3); texts('you'); tap(w('إعدادات رمضان','Ramadan settings'),wait=3); texts('ram'); shot('ramset'); crash()
if PART=='small':
    sh('wm','size','720x1280'); sh('wm','density','320'); sh('settings','put','system','font_scale','1.5'); time.sleep(3)
    install(); shot('auth'); onboard(allow); shot('today'); tabs()
    tap(r'^\s*حسابي(\s|$)',wait=3)
    for page in ['المظهر','الأذان|الصلاة','الإشعارات','رمضان','النسخ']:
        if tap(page,wait=3,opt=True): shot('p_'+page.split('|')[0]); swipe_up(); shot('q_'+page.split('|')[0]); back()
    sh('cmd','uimode','night','yes'); time.sleep(3); shot('night'); crash()
