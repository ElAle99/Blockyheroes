"""Validate completion markers and record the evidence shipped with 0.3.4."""
from pathlib import Path
import hashlib, json, re, struct

ROOT=Path(__file__).resolve().parents[1]
SUITES={'smoke_test':36,'systems_test':124,'ui_test':91,'powers_test':61,
        'adventure_test':25,'movement_test':25,'progress_v03_test':6,
        'graphical_test':10,'graphical_powers':13,'polish_test':318,'polish_graphics':666,'ending_test':252,'goal_graphics':24,'music_test':42,'audio_graphics':33,'hearts_test':228,'hearts_graphics':9}

def checked_log(path):
    text=path.read_text(encoding='utf8',errors='replace')
    if re.search(r'SCRIPT ERROR|FAIL[: ]|ERROR: (?!Failed to read the root certificate store)',text):
        raise RuntimeError(f'Unresolved test/engine error: {path.name}')
    return text

def summarize():
    folder=ROOT/'docs/v0.3.4'
    results={}
    for name,expected in SUITES.items():
        text=checked_log(folder/f'{name}.log')
        count=len(re.findall(r'^PASS(?::| )',text,re.M))
        if count!=expected:raise RuntimeError(f'{name}: {count} checks, expected {expected}')
        results[name]=count
    for name,count in [('packaged-powers',61),('packaged-graphics',13),('packaged-polish',318),('packaged-ending',252),('packaged-music',42),('packaged-hearts',228)]:
        text=checked_log(folder/f'{name}.log')
        if len(re.findall(r'^PASS(?::| )',text,re.M))!=count:raise RuntimeError(f'Incomplete {name}')
    text=checked_log(folder/'routes-final.log')
    matches=re.findall(r'PASS ROUTE: hero=(\d) stage=(\d) seconds=([\d.]+) retries=(\d+) powers=(\d+) hp=(\d+)',text)
    if 'ROUTES: 12/12 complete' not in text or len(matches)!=12:
        raise RuntimeError('The final physical traversal suite is incomplete')
    routes=[dict(hero=int(h),stage=int(s),seconds=float(t),checkpoint_retries=int(r),powers_used=int(p),hearts_remaining=int(hp)) for h,s,t,r,p,hp in matches]
    if {(r['hero'],r['stage']) for r in routes}!={(h,s) for h in range(4) for s in range(3)}:
        raise RuntimeError('Missing hero/stage traversal')
    summary={'version':'0.3.4','checks':sum(results.values()),'suites':results,
             'physical_routes':routes,'timing_seconds':[min(r['seconds'] for r in routes),max(r['seconds'] for r in routes)],
             'uses_normal_checkpoint_retries':True,'human_fun_playtest_performed':False}
    (folder/'route-summary.json').write_text(json.dumps(summary,indent=2,ensure_ascii=False),encoding='utf8')
    names=['Niko','Luma','Bloop','Trix'];lines=['| Héroe | Bosque | Fábrica | Castillo |','|---|---:|---:|---:|']
    for h,name in enumerate(names):
        row=[]
        for s in range(3):
            r=next(r for r in routes if r['hero']==h and r['stage']==s);seconds=round(r['seconds'])
            row.append(f"{seconds//60}:{seconds%60:02d} ({r['checkpoint_retries']} reint.)")
        lines.append('| '+name+' | '+' | '.join(row)+' |')
    (folder/'routes-table.md').write_text('\n'.join(lines)+'\n',encoding='utf8')
    exe=ROOT/'build/windows-v0.3.4/BlockyHeroes.exe'
    fingerprint=hashlib.sha256(exe.read_bytes()).hexdigest()
    validation={'version':'0.3.4','engine':'4.7.2.stable','checks':summary['checks'],
                'routes_completed':12,'exe_sha256':fingerprint,'exe_bytes':exe.stat().st_size}
    validation['additional_export_checks']={'powers':61,'graphical_powers':13,'polish':318,'ending':252,'music':42,'complete_music_loops_reference':'0.3.2'}
    smoke=folder/'zip-smoke.log'
    validation['portable_smoke']=smoke.is_file() and 'PASS ZIP_SMOKE' in checked_log(smoke)
    validation['audio_unchanged_since']='0.3.2'
    validation['music_tracks']=json.loads((folder/'music-audit.json').read_text(encoding='utf8'))
    validation['full_music_playback']=json.loads((folder/'full-music-validation.json').read_text(encoding='utf8'))
    images={}
    for path in (ROOT/'captures/v0.3.4').rglob('*.png'):
        header=path.read_bytes()[:24]
        if header[:8]!=b'\x89PNG\r\n\x1a\n':raise RuntimeError(f'Invalid PNG {path}')
        images[str(path.relative_to(ROOT))]=struct.unpack('>II',header[16:24])
    validation['screenshots']=images
    (folder/'validation-summary.json').write_text(json.dumps(validation,indent=2),encoding='utf8')
    print(f"PASS EVIDENCE: {summary['checks']} checks, 12 physical routes, {len(images)} PNG captures")
    return validation

if __name__=='__main__':summarize()
