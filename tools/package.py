"""Create reproducible reviewable game/source ZIPs using the Python standard library."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
import hashlib, json, shutil
from summarize_tests import summarize

ROOT=Path(__file__).resolve().parents[1]
VERSION='0.3.4'

def main():
    summarize()
    target=ROOT/'dist'/f'BlockyHeroes-v{VERSION}'
    target.mkdir(parents=True,exist_ok=True)
    exe=ROOT/'build/windows-v0.3.4/BlockyHeroes.exe'
    if not exe.is_file():raise SystemExit('Missing release executable; export it first.')
    if exe.read_bytes()[-4:]!=b'GDPC':raise SystemExit('Embedded game pack footer missing.')
    shutil.copy2(exe,target/'BlockyHeroes.exe')
    shutil.copy2(ROOT/'README.md',target/'README.md')
    docs=target/'docs';docs.mkdir(exist_ok=True)
    shutil.copy2(ROOT/'docs/REPORTE-0.3.4.md',docs/'REPORTE-0.3.4.md')
    for name in ['smoke_test','systems_test','ui_test','powers_test','adventure_test','movement_test','progress_v03_test','graphical_test','graphical_powers','routes-final','packaged-powers','zip-smoke','polish_test','polish_graphics','packaged-polish','ending_test','packaged-ending','goal_graphics','music_test','music_full_loops','packaged-music','audio_graphics','hearts_test','packaged-hearts','hearts_graphics']:
        source=ROOT/'docs/v0.3.4'/f'{name}.log'
        if source.is_file():shutil.copy2(source,docs/source.name)
    for name in ['packaged-graphics.log','route-summary.json','validation-summary.json','routes-table.md','hearts-audit.json','level-audit.json','music-audit.json','audio-validation.json','full-music-validation.json','preserved-systems.json']:
        shutil.copy2(ROOT/'docs/v0.3.4'/name,docs/name)
    captures=target/'captures';captures.mkdir(exist_ok=True)
    for file in (ROOT/'captures/v0.3.4').rglob('*.png'):
        destination=captures/file.relative_to(ROOT/'captures/v0.3.4')
        destination.parent.mkdir(parents=True,exist_ok=True)
        shutil.copy2(file,destination)
    license_dir=target/'LICENSES';license_dir.mkdir(exist_ok=True)
    for name in ['GODOT-LICENSE.txt','GODOT-COPYRIGHT.txt']:
        shutil.copy2(ROOT/'.tools'/name,license_dir/name)
    shutil.copy2(ROOT/'assets/ART_LICENSE.txt',license_dir/'BLOCKY-ART.txt')
    shutil.copy2(ROOT/'assets/audio/music/LEEME_INTEGRACION_GODOT.md',license_dir/'MUSIC-README.md')
    manifest={'version':VERSION,'engine':'4.7.2.stable','platform':'Windows x86_64','embedded_pack':True,
              'exe_sha256':hashlib.sha256(exe.read_bytes()).hexdigest(),'exe_bytes':exe.stat().st_size}
    (target/'manifest.json').write_text(json.dumps(manifest,indent=2),encoding='utf8')
    game_zip=ROOT/'dist'/f'BlockyHeroes-v{VERSION}-Windows.zip'
    with ZipFile(game_zip,'w',ZIP_DEFLATED,compresslevel=6) as z:
        for file in sorted(target.rglob('*')):
            if file.is_file():z.write(file,file.relative_to(target.parent))
    source_zip=ROOT/'dist'/f'BlockyHeroes-v{VERSION}-Proyecto.zip'
    excluded={'.git','.godot','.tools','.runtime','dist','backups','build','__pycache__'}
    with ZipFile(source_zip,'w',ZIP_DEFLATED,compresslevel=6) as z:
        for file in sorted(ROOT.rglob('*')):
            relative=file.relative_to(ROOT)
            if file.is_file() and not any(part in excluded for part in relative.parts) and relative != Path('docs/v0.3.4/package.log') and not file.name.endswith(('.log1','.log2','.log3')):
                z.write(file,Path('BlockyHeroes-0.3.4')/relative)
    for archive in [game_zip,source_zip]:
        with ZipFile(archive) as z:
            error=z.testzip()
            if error:raise SystemExit(f'ZIP CRC error: {error}')
            print(f'PASS ZIP: {archive.name}: {len(z.namelist())} files, {archive.stat().st_size} bytes')
    print(json.dumps(manifest,indent=2))

if __name__=='__main__':main()
