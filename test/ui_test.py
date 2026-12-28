# Imita a KsuWebUI: sirve webroot en https://mui.kernelsu.org y ejecuta el motor real con Android simulado.
import subprocess, os, sys, pathlib, shutil, tempfile, time
from playwright.sync_api import sync_playwright
H=pathlib.Path(__file__).resolve().parent.parent; T=pathlib.Path(tempfile.mkdtemp()); shutil.copytree(H/'module',T/'mod'); b=T/'bin'; b.mkdir()
def w(n,s): (b/n).write_text('#!/bin/sh\n'+s); (b/n).chmod(0o755)
pk=['com.tencent.ig','com.mobile.legends','com.dts.freefireth','com.activision.callofduty.shooter','com.indie.uni','com.banco.app','com.whatsapp','com.android.chrome']
w('pm','printf "%s\\n" '+' '.join('package:'+p for p in pk)); w('settings','echo null')
for n in ('cmd','setprop','svc'): w(n,':')
for n in ('am','monkey'): w(n,f'echo "{n} $*" >> {T}/log')
w('getprop','case $1 in ro.build.version.sdk) echo 35;; ro.product.model) echo 2412DPC0AG;; *) echo arm64-v8a;; esac'); w('dumpsys','echo fps=120.0')
w('logcat','echo "I KAMALEON: com.dts.freefireth -> Infinix X6891 (5)"'); w('magisk','case "$*" in *SELECT*) echo value=1;; *) exit 1;; esac')
(T/'mod/detected.conf').write_text('com.indie.uni\n'); out=pathlib.Path(sys.argv[1]); out.mkdir(exist_ok=True)
deny=[False]
def ex(c):
    if deny[0]: return [1,'','Permission denied']
    r=subprocess.run(['sh','-c',c.replace('/data/adb/modules/kamaleon_fps',str(T/'mod'))],env={**os.environ,'PATH':f'{b}:'+os.environ['PATH']},capture_output=True,text=True); return [r.returncode,r.stdout,r.stderr]
ex('sh /data/adb/modules/kamaleon_fps/kamaleon.sh apply')
# Solo lo que ofrecen hasta las versiones viejas de la app: exec y toast.
JS="window.ksu={toast(){},exec(c,o,cb){pyexec(c).then(r=>window[cb](...r))}}"
with sync_playwright() as p:
    br=p.chromium.launch(); pg=br.new_page(viewport={'width':392,'height':870},device_scale_factor=2); errs=[]
    pg.on('pageerror',lambda e:errs.append(str(e))); pg.on('dialog',lambda d:d.accept()); pg.expose_function('pyexec',ex); pg.add_init_script(JS)
    pg.route('https://mui.kernelsu.org/**',lambda r:r.fulfill(status=200,content_type='text/html',body=(T/'mod/webroot/index.html').read_text()) if r.request.url.endswith('index.html') else r.fulfill(status=404))
    pg.goto('https://mui.kernelsu.org/index.html'); pg.wait_for_selector('.game')
    idle=lambda:(pg.wait_for_timeout(150),pg.wait_for_function("!document.body.classList.contains('busy')")); conf=lambda:(T/'mod/active.conf').read_text(); head=lambda n:pg.locator('.head',has_text=n)
    assert pg.locator('.game').count()==5 and 'ya aplicado' in head('Free Fire').inner_text()
    pg.wait_for_timeout(900); pg.screenshot(path=out/'a.png',full_page=True)
    if 'Call of Duty' not in pg.inner_text('#says'): head('Call of Duty').click()
    assert 'iQOO Z9 Turbo+' in pg.inner_text('#says')
    seen=[]
    for _ in range(5):
        pg.get_by_text('No salió, probar otra').click(); idle(); pg.wait_for_timeout(300); seen.append(next(l.split('|')[2] for l in conf().split('\n') if l.startswith('com.activision.callofduty.shooter|')))
    assert seen==['PLK110','Lenovo TB-9707F','NX809J','V2417A','PLK110'],seen; assert 'monkey -p com.activision' in (T/'log').read_text()
    pg.get_by_label('Otra piel para Call of Duty Mobile').select_option('rog8'); idle(); assert 'callofduty.shooter|asus' in conf()
    pg.locator('.skins button',has_text='Natural').click(); idle(); assert 'callofduty' not in ''.join(l for l in conf().split('\n') if '.shooter|' in l); assert 'teléfono real' in pg.inner_text('#says')
    pg.wait_for_timeout(800); pg.screenshot(path=out/'b.png')
    pg.get_by_role('button',name='Automático',exact=True).click(); idle(); assert 'shooter|vivo|V2417A' in conf(); assert 'com.activision.callofduty.shooter = iqooz9turbo' in pg.text_content('#diag')
    pg.wait_for_timeout(800); pg.evaluate('scrollTo(0,0)'); pg.screenshot(path=out/'b.png',full_page=True)
    pg.click('#more'); assert 'whatsapp' not in pg.inner_text('#games') and 'chrome' not in pg.inner_text('#games')
    pg.click('#youtube'); pg.click('#telegram'); pg.wait_for_timeout(500); lg=(T/'log').read_text(); assert '@martin28_tech' in lg and 't.me/+h6CACVPbhrxmMzYx' in lg
    pg.fill('#q','banco'); assert pg.locator('.game').count()==1; pg.fill('#q','')
    for wd in (320,392,800):
        pg.set_viewport_size({'width':wd,'height':800}); assert pg.evaluate('document.documentElement.scrollWidth<=innerWidth'),wd
    deny[0]=True; pg.reload(); pg.get_by_text('Reintentar').wait_for(); deny[0]=False; pg.get_by_text('Reintentar').click(); pg.wait_for_selector('.game')
    assert not errs,errs; br.close()
print('UI OK')
