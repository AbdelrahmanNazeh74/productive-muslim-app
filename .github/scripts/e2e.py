import subprocess,re,time,sys,io,base64
from PIL import Image
APP='com.abdelrahmannazeh.betweenprayers'
def sh(*a): return subprocess.run(['adb','shell',*a],capture_output=True,text=True).stdout
def dump():
    for _ in range(4):
        sh('uiautomator','dump','/sdcard/u.xml'); x=sh('cat','/sdcard/u.xml')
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
            if (cls and c.endswith(cls)) or (not cls and re.search(t,txt)):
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
    for t in ['القرآن','العادات','الإحصاءات|التحليلات|الرؤى','حسابي','اليوم']:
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
    d=sh('date','-d','@'+str(now//1000+86400),'+%m%d').strip(); sh('date',d+'0945'+'2027.00'); sh('am','broadcast','-a','android.intent.action.TIME_SET'); print('CHECK clock',sh('date').strip(),sh('getprop','persist.sys.timezone').strip())
    for k in range(18):
        time.sleep(30)
        x=[l.strip()[:120] for l in notes().splitlines() if 'android.title' in l]; 
        if k%4==0: print('TEXT',sh('date').strip(),x,flush=True)
        if any('الظهر' in y for y in x): audio('adhan'); break
    check('adhan notice with the app closed',any('الظهر' in y for y in x),x); shot('adhan'); crash()
if PART=='small':
    sh('wm','size','720x1280'); sh('wm','density','320'); sh('settings','put','system','font_scale','1.5'); time.sleep(3)
    install(); shot('auth'); onboard(allow); shot('today'); tabs()
    tap(r'^\s*حسابي(\s|$)',wait=3)
    for page in ['المظهر','الأذان|الصلاة','الإشعارات','رمضان','النسخ']:
        if tap(page,wait=3,opt=True): shot('p_'+page.split('|')[0]); swipe_up(); shot('q_'+page.split('|')[0]); back()
    sh('cmd','uimode','night','yes'); time.sleep(3); shot('night'); crash()
