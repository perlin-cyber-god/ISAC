"""Independent NumPy reference for topology-grid Bayesian update.

This is an abstract Bernoulli detector, not MATLAB IQ/CFAR execution.
Used to check model weight normalization and likely qualitative behavior.
"""
import numpy as np
from pathlib import Path

def bank(reverse=True):
    n=8; eye=np.eye(n); mats=[eye, np.ones((n,n))/n]
    names=['static','iid']
    for direction in ([1,-1] if reverse else [1]):
        for rate in (.20,.50,.72,.90):
            mat=(1-rate)*eye.copy()
            for i in range(n):
                mat[i,(i+direction)%n]+=rate
            mats.append(mat);names.append('clockwise' if direction==1 else 'reverse')
    return np.asarray(mats),names

def simulate(mode, seed, policy, slots=240, pd=.999, pfa=.082):
    rng=np.random.default_rng(seed)
    truth=np.zeros(slots,dtype=int);truth[0]=int(rng.integers(8))
    for t in range(1,slots):
        if mode=='static':truth[t]=truth[t-1]
        elif mode=='iid':truth[t]=int(rng.integers(8))
        elif mode=='ring':truth[t]=(truth[t-1]+int(rng.random()<.72))%8
        elif mode=='reverse':truth[t]=(truth[t-1]-int(rng.random()<.72))%8
        elif mode=='ring_to_static':truth[t]=(truth[t-1]+int(rng.random()<.72))%8 if t<slots//2 else truth[t-1]
        elif mode=='reverse_to_ring':truth[t]=(truth[t-1]-int(rng.random()<.72))%8 if t<slots//2 else (truth[t-1]+int(rng.random()<.72))%8
    obs=rng.random((slots,8))<pfa
    for t in range(slots):obs[t,truth[t]]=rng.random()<pd
    mat,names=bank(reverse=policy!='fwd_only')
    m=len(names); weights=np.ones(m)/m; beliefs=np.ones((m,8))/8
    epsilon={'bayes':0.,'eps05':.05,'share01':.05,'fwd_only':.05}[policy]
    share=.01 if policy=='share01' else 0.
    # independent action stream for paired simulated observations
    choose=np.random.default_rng(seed+8763)
    hits=0;false=0
    for t in range(slots):
        alpha=.5 if t==0 else 1.
        beliefs=(1-alpha)*beliefs + alpha*np.einsum('mi,mij->mj',beliefs,mat)
        predicted=weights @ beliefs
        ch=int(np.argmax(predicted))
        if choose.random()<epsilon:ch=int(choose.integers(8))
        event=bool(obs[t,ch]);on_target=(truth[t]==ch)
        hits+=int(event and on_target)
        false+=int(event and not on_target)
        like=np.full(8,pfa if event else 1-pfa)
        like[ch]=pd if event else 1-pd
        evidence=np.sum(beliefs*like[None,:],axis=1)
        assert np.all(evidence>0)
        beliefs=beliefs*like[None,:]/evidence[:,None]
        prior=(1-share)*weights+share/m
        weights=prior*evidence
        weights/=np.sum(weights)
        assert np.isclose(weights.sum(),1.) and np.all(weights>=0)
        assert np.max(np.abs(beliefs.sum(axis=1)-1))<1e-10
    return hits/slots,false,dict(zip(names, weights))

if __name__=='__main__':
    results=[]
    for mode in ['ring','reverse','static','iid','ring_to_static','reverse_to_ring']:
        for policy in ['bayes','eps05','share01','fwd_only']:
            z=[simulate(mode,935003+i*3,policy,180) for i in range(70 if mode in ('ring','reverse','static','iid') else 40)]
            yields=np.array([v[0] for v in z]);false=np.array([v[1] for v in z])
            results.append((mode,policy,float(yields.mean()),float(yields.std(ddof=1)/np.sqrt(len(yields))),float(false.mean())))
    out=Path(__file__).resolve().parent/'reference_topology_summary.csv'
    out.write_text('scenario,policy,meanYield,sem,meanFalsePer180\n'+'\n'.join(f'{a},{b},{c:.6f},{d:.6f},{e:.4f}' for a,b,c,d,e in results)+'\n')
    print('Independent Bernoulli-detector reference (NOT MATLAB IQ):')
    for a,b,c,d,e in results:print(f'{a:8} {b:8} yield {c*100:5.1f}% +/-{d*100*1.96:4.1f} pp, false/180 {e:.1f}')
    print('Saved',out)
