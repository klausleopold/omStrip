"""Move a window between workspaces or along a scrolling layout."""
import json, subprocess, sys, re, time

def query(workspace):
    return sorted([w for w in json.loads(subprocess.check_output(['hyprctl','-j','clients'],timeout=3)) if w['workspace']['id']==workspace and w['mapped'] and not w['hidden']],key=lambda w:(w['at'][0],w['at'][1],w['address']))

def dispatch(expr):
    result=subprocess.check_output(['hyprctl','dispatch',expr],timeout=3,text=True).strip()
    if result!='ok': raise RuntimeError(result)

def move(source,target,origin,dest):
    if not re.fullmatch(r'0x[0-9a-fA-F]+',source) or (target and not re.fullmatch(r'0x[0-9a-fA-F]+',target)) or min(origin,dest)<=0:
        raise ValueError('invalid window or workspace')
    ids=[w['address'] for w in query(origin)]
    if source not in ids: raise ValueError('source moved')
    if target and target not in [w['address'] for w in query(dest)]: raise ValueError('target moved')
    if origin!=dest:
        dispatch(f'hl.dsp.window.move({{workspace = "{dest}", window = "address:{source}"}})')
        time.sleep(.2)
    if not target: return
    rows=query(dest)
    # Floating windows have no scrolling slots to swap.
    if any(w['floating'] for w in rows if w['address'] in (source,target)): return
    ids=[w['address'] for w in rows if not w['floating']]
    start,end=ids.index(source),ids.index(target)
    dispatch(f'hl.dsp.focus({{window = "address:{source}"}})')
    for _ in range(abs(end-start)):
        dispatch('hl.dsp.window.swap({ direction = "'+('r' if end>start else 'l')+'" })')
        time.sleep(.15)

if __name__=='__main__':
    source,target,origin,dest=sys.argv[1:]
    move(source,target,int(origin),int(dest))
