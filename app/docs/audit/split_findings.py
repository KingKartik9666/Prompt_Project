import json, re, sys, os

here = os.path.dirname(os.path.abspath(__file__))
d = json.load(open(os.path.join(here, 'swarm-final.json'), encoding='utf-8'))


def norm(p):
    p = p.replace('\\', '/')
    p = re.sub(r'^(k:/Prompt/)?(app/)+', '', p, flags=re.I)
    return p


groups = {'desktop': [], 'ui': [], 'done': []}
for f in d['confirmed']:
    p = norm(f['file'])
    f['file'] = p
    if p.startswith('crates/qcore') or 'content/topics' in p:
        g = 'done'
    elif p.startswith('crates/ui') and 'Router JSON failure' not in f['title']:
        g = 'ui'
    else:
        g = 'desktop'
    groups[g].append(f)

for g in ['desktop', 'ui']:
    fs = sorted(groups[g], key=lambda f: (f['file'], f['line']))
    out = []
    for i, f in enumerate(fs):
        sev = ', '.join(v['severity'] for v in f['verdicts'])
        out.append(f"=== FINDING {g.upper()}-{i + 1}: [claimed {f['severity']}; verifiers: {sev}] {f['title']}\n"
                   f"Location: {f['file']}:{f['line']}   (lens: {f['lens']})\n")
        for k, label in [('description', 'CLAIM'), ('repro', 'REPRO'), ('fix', 'ATTACKER-PROPOSED FIX')]:
            if f.get(k):
                out.append(f"{label}:\n{f[k]}\n")
        for j, v in enumerate(f['verdicts']):
            out.append(f"VERIFIER {j + 1} (real={v['real']}, severity={v['severity']}) EVIDENCE:\n{v['evidence']}\n"
                       f"VERIFIER {j + 1} RECOMMENDED FIX:\n{v['fix']}\n")
        out.append('\n')
    open(os.path.join(here, f'findings-{g}.txt'), 'w', encoding='utf-8').write('\n'.join(out))
    print(g, len(fs))
    for f in fs:
        print('   ', f['file'], f['line'], '|', f['title'][:95])
print('already fixed (qcore/content):', len(groups['done']))
