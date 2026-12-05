#!/usr/bin/env python3
"""or.py JOBS.json OUTDIR — jobs: [{id, model, prompt, aspect}] ; parallel, records cost."""
import json, sys, base64, urllib.request, pathlib, concurrent.futures as cf
key = [l.split('=',1)[1].strip().strip('"\'') for l in open('/home/domin/Hit10/.env') if l.startswith('OPENROUTER_API_KEY')][0]
jobs = json.load(open(sys.argv[1])); out = pathlib.Path(sys.argv[2]); out.mkdir(parents=True, exist_ok=True)
def run(j):
    dest = out / (j['id'] + '.png')
    if dest.exists(): return j['id'], 'skip', 0
    content = [{"type": "text", "text": j['prompt']}]
    for r in j.get('refs', []):
        b = base64.b64encode(open(r,'rb').read()).decode()
        content.append({"type":"image_url","image_url":{"url":"data:image/png;base64,"+b}})
    p = {"model": j['model'], "messages": [{"role": "user", "content": content}],
         "modalities": j.get("modalities", ["image", "text"]), "image_config": {"aspect_ratio": j.get('aspect', '1:1')}}
    if j.get('endpoint') == 'images':
        p = {"model": j['model'], "prompt": j['prompt'], "aspect_ratio": j.get('aspect', '1:1'), **j.get('extra', {})}
        if j.get('refs'):
            p["input_references"] = [{"type": "image_url", "image_url": {"url": "data:image/" + ("jpeg" if open(r,'rb').read(3)==b'\xff\xd8\xff' else "png") + ";base64," + base64.b64encode(open(r,'rb').read()).decode()}} for r in j['refs']]
        req = urllib.request.Request("https://openrouter.ai/api/v1/images", data=json.dumps(p).encode(),
            headers={"Authorization": f"Bearer {key}", "Content-Type": "application/json", "X-Title": "Hit10 art"})
        try:
            with urllib.request.urlopen(req, timeout=400) as r: res = json.load(r)
        except urllib.error.HTTPError as e:
            return j['id'], 'HTTP %s %s' % (e.code, e.read().decode()[:300]), 0
        except Exception as e:
            return j['id'], 'ERR ' + str(e), 0
        cost = (res.get('usage') or {}).get('cost', 0)
        if not res.get('data'): return j['id'], 'noimg ' + str(res)[:300], cost
        dest.write_bytes(base64.b64decode(res['data'][0]['b64_json']))
        json.dump({**j, 'cost': cost}, open(out / (j['id'] + '.json'), 'w'))
        return j['id'], 'ok', cost
    req = urllib.request.Request("https://openrouter.ai/api/v1/chat/completions", data=json.dumps(p).encode(),
        headers={"Authorization": f"Bearer {key}", "Content-Type": "application/json", "X-Title": "Hit10 art"})
    try:
        with urllib.request.urlopen(req, timeout=400) as r: res = json.load(r)
    except urllib.error.HTTPError as e:
        return j['id'], 'HTTP %s %s' % (e.code, e.read().decode()[:300]), 0
    except Exception as e:
        return j['id'], 'ERR ' + str(e), 0
    msg = (res.get('choices') or [{}])[0].get('message') or {}
    imgs = msg.get('images') or []
    cost = (res.get('usage') or {}).get('cost', 0)
    if not imgs: return j['id'], 'noimg ' + str(res)[:300], cost
    dest.write_bytes(base64.b64decode(imgs[0]['image_url']['url'].split(',', 1)[1]))
    json.dump({**j, 'cost': cost, 'usage': res.get('usage')}, open(out / (j['id'] + '.json'), 'w'))
    return j['id'], 'ok', cost
tot = 0
with cf.ThreadPoolExecutor(int(__import__("os").environ.get("PAR", 8))) as ex:
    for i, s, c in ex.map(run, jobs):
        tot += c or 0; print(i, s, c, flush=True)
print('TOTAL', round(tot, 4))
