"""Regenerate the descriptive supplement from pinned summaries, never outcomes."""
import csv
import math
import re
from pathlib import Path
from statistics import median

if not __debug__:
    raise RuntimeError("Do not disable assertions")
root = Path(__file__).resolve().parent
src = root / "data"


def article(path):
    return (root.parents[2] / path).read_text()


def save(name,rows):
    with open(name+'.csv','w',newline='') as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]),lineterminator='\n')
        w.writeheader()
        w.writerows(rows)

rows=list(csv.DictReader((src/'ledger.csv').open()))
assert len(rows)==296 and all(r['article_equivalence']=='UNVERIFIED' for r in rows)
assert len({(r['unit'],r['method']) for r in rows})==296
for r in rows:
    if r['lane']=='MQ-hold':
        assert r['reason'] and not any(r[k] for k in ('targets','realized','expected','seed','parents','reference','baseline'))
        continue
    assert r['method'] in ('vb','mcmc') and int(r['seed'])>0
    parents=r['parents'].split(';')
    assert len(set(parents))==len(parents)==(1 if r['method']=='vb' else 3)
    assert all(re.fullmatch('[0-9a-f]{64}',h) for h in parents)
    for field in ['reference','realized']+(['expected','baseline'] if r['lane']=='MQ' else []):
        assert math.isfinite(float(r[field])) and float(r[field])>0
stand=[r for r in rows if r['lane']=='standalone']
mq=[r for r in rows if r['lane']!='standalone']
roles=['independent_AL','independent_exAL','joint_AL','joint_exAL']
short=['I-AL','I-exAL','J-AL','J-exAL']
names=dict(normal_bridge='Gaussian',laplace_bridge='Laplace',
 gaussian_mixture_bridge='Mixture',asymmetric_laplace_tail='Asymmetric',
 student_t_location_scale='Student t',persistent_heavy_tail='Persistent',
 regime_shift='Regime shift',nonlinear_reservoir_friendly='Nonlinear')
paper=list(csv.DictReader(article('tables/joint_qdesn_corrected_v3_selected_64_score_summary.csv').splitlines()))
assert len(paper)==64
# Map main.tex 923-928 in the order of names, using posterior scores, not canonical scores.
published=[0,0,2,3,0,1,0,2]
def minimum(scores):
    if None in scores:return 'incomplete'
    return short[scores.index(min(scores))] if scores.count(min(scores))==1 else 'tie'
old={}
for scenario,claim in zip(names,published):
    subset=[r for r in paper if r['scenario_id']==scenario and r['inference_method']=='mcmc']
    by_role={r['fit_structure']+'_'+r['likelihood_family']:r for r in subset}
    assert len(subset)==len(by_role)==4
    old[scenario]=minimum([float(by_role[k]['posterior_score_mean']) for k in roles])
    assert old[scenario]==short[claim]

def index(data,key,count):
    out={key(r):r for r in data}
    assert len(data)==len(out)==count
    return out
s=index(stand,lambda r:(r['N'],r['scenario'],float(r['tau']),r['method'],r['model']),168)
m=index(mq,lambda r:(r['unit'],r['method']),128)
assert all(r['targets']=='990' for r in rows if r['lane']!='MQ-hold')
holds=[dict(unit=r['unit'],method=r['method'],reason=r['reason']) for r in mq if r['lane']=='MQ-hold']
assert len(holds)==31
save('holds',sorted(holds,key=lambda x:(x['unit'],x['method'])))
def line(*cells):
    return ' & '.join(map(str,cells))+r' \\'
def fmt(x):
    return 'H' if x is None else f'{x:.5f}'
def table(header,body):
    return '\n'.join([r'\begin{center}\small\begin{tabular}{l'+'r'*(len(header)-1)+'}',r'\toprule',line(*header),r'\midrule',*body,r'\bottomrule\end{tabular}\end{center}'])
single=[]
grid=[]
for n in ['500','1300']:
    body=[]
    for scenario in ['normal','laplace','gausmix']:
        for tau in [.05,.1,.25,.5,.75,.9,.95]:
            rr=[s[n,scenario,tau,method,model] for method in ['vb','mcmc'] for model in ['qdesn_al','qdesn_exal']]
            assert len({r['reference'] for r in rr})==1
            vals=[float(rr[0]['reference'])]+[float(r['realized']) for r in rr]
            single.append(dict(N=n,scenario=scenario,tau=tau,reference=vals[0],VB_AL=vals[1],VB_exAL=vals[2],MCMC_AL=vals[3],MCMC_exAL=vals[4]))
            body.append(line(scenario if tau==.05 else '',f'{tau:.2f}',*map(fmt,vals)))
    Path('single'+n+'.tex').write_text(table(['Family','Level','Ref.','VB AL','VB exAL','MC AL','MC exAL'],body))
    for metric in ['expected','realized']:
        body=[]
        for method in ['vb','mcmc']:
            for scenario,label in names.items():
                rr=[m[scenario+'_'+n+'/'+role,method] for role in roles]
                ref='baseline' if metric=='expected' else 'reference'
                base=[float(r[ref]) for r in rr if r[ref]]
                assert not base or max(base)-min(base)<1e-10
                reference=base[0] if base else None
                vals=[float(r[metric]) if r[metric] else None for r in rr]
                assert all((v is None)==(r['lane']=='MQ-hold') for v,r in zip(vals,rr))
                assert len(base)==sum(v is not None for v in vals)
                grid.append(dict(N=n,scenario=scenario,method=method,metric=metric,reference=reference,
                    **dict(zip(roles,vals)),available=len(base),minimum=minimum(vals),
                    historic_posterior_minimum=old[scenario] if n=='1300' and method=='mcmc' else ''))
                body.append(line(label,method.upper(),fmt(reference),*map(fmt,vals)))
            if method=='vb':body.append(r'\midrule')
        Path(metric+n+'.tex').write_text(table(['Mechanism','Fit','Ref.',*short],body))
save('standalone',single)
save('mq',grid)
for n in ['500','1300']:
    for method in ['vb','mcmc']:
        g=[r for r in grid if r['metric']=='expected' and r['N']==n and r['method']==method]
        counts=sum(r['available']==4 for r in g),sum(r['available'] for r in g)
        assert counts=={('500','vb'):(7,29),('500','mcmc'):(1,17),
                        ('1300','vb'):(7,31),('1300','mcmc'):(1,20)}[n,method]
        print(n,method,'complete grids, issued',counts)
        if n=='1300' and method=='mcmc':
            assert [(r['scenario'],r['minimum']) for r in g if r['available']==4]==[('persistent_heavy_tail','I-exAL')]
paired=[]
for row in grid:
    if row['metric']!='expected':
        continue
    for likelihood in ('AL','exAL'):
        base=row['independent_'+likelihood]
        joint=row['joint_'+likelihood]
        if base is not None and joint is not None:
            paired.append(dict(N=row['N'],scenario=row['scenario'],method=row['method'],
                               likelihood=likelihood,expected_pct=100*(joint/base-1)))
save('paired',paired)
changes=[r['expected_pct'] for r in paired]
assert len(changes)==41 and sum(v<0 for v in changes)==11
assert round(median(changes),2)==.78
assert sum(float(r['realized'])<float(r['reference']) for r in stand)==168
assert sum(float(r['realized'])<float(r['reference']) for r in mq if r['targets'])==70
assert sum(float(r['expected'])<float(r['baseline']) for r in mq if r['targets'])==67
tail=[r for r in mq if r['scenario']=='persistent_heavy_tail']
assert len(tail)==15 and all(float(r['expected'])>float(r['baseline']) for r in tail)
assert sum(bool(r['prefix300_pct'] and r['prefix500_pct']) for r in stand)==18

# Configuration and training parity do not establish forecast parity.
dynamic = index(list(csv.DictReader((src / 'dynamic_map.csv').open())), lambda r: r['key'], 168)
vb = index(list(csv.DictReader((src / 'training_match.csv').open())), lambda r: r['key'], 84)
assert set(vb) == {key for key in dynamic if key.endswith('/vb')}
assert all(r['permission'] == 'NO_TEST' for r in dynamic.values())
assert sum(not r['initial_receipt'] for r in dynamic.values()) == 42
for key, r in vb.items():
    assert r['sha256'] == dynamic[key]['initial_receipt']
    assert 0 <= float(r['max_error']) < 1e-9
references = index(list(csv.DictReader((src / 'reference_parity.csv').open())), lambda r: r['key'], 16)
assert all(r['matched_tuning'] == 'False' for r in references.values())
