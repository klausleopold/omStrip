import json, subprocess, sys, re, time
source,target,workspace=sys.argv[1:]
assert all(re.fullmatch(r'0x[0-9a-fA-F]+', a) for a in (source,target))
def query():
    return sorted([w for w in json.loads(subprocess.check_output(['hyprctl','-j','clients'])) if str(w['workspace']['id'])==workspace and w['mapped'] and not w['hidden'] and not w['floating']],key=lambda w:(w['at'][0],w['at'][1]))
def dispatch(expr):
    subprocess.run(['hyprctl','dispatch',expr],check=True,capture_output=True)
rows=query(); ids=[w['address'] for w in rows]
if source not in ids or target not in ids: sys.exit(1)
start,end=ids.index(source),ids.index(target)
dispatch(f'hl.dsp.focus({{window = "address:{source}"}})')
for _ in range(abs(end-start)):
    dispatch('hl.dsp.window.swap({ direction = "'+('r' if end>start else 'l')+'" })')
    time.sleep(.12)
