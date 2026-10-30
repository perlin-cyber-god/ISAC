"""Independent abstract-detector reference; NOT MATLAB IQ/CFAR results.
State HMM switching vs weight-only share on paired Bernoulli observations.
"""
from pathlib import Path
import numpy as np

NCH=8;RATES=(.20,.50,.72,.90)

def model_bank():
    I=np.eye(NCH);T=[I,np.ones((NCH,NCH))/NCH]
    for direction in (1,-1):
        for rate in RATES:
            mat=(1-rate)*I.copy()
            for i in range(NCH):mat[i,(i+direction)%NCH]+=rate
            T.append(mat)
    return np.array(T)

def draw_truth(rng,scenario,nslots=200):
    a,b=scenario.split('_to_');ch=int(rng.integers(NCH))
    truth=np.empty(nslots,dtype=int)
    for t in range(nslots):
        if t>0:
            mode=a if t<nslots//2 else b
            if mode=='ring':ch=(ch+int(rng.random()<.72))%NCH
            elif mode=='reverse':ch=(ch-int(rng.random()<.72))%NCH
            elif mode=='iid':ch=int(rng.integers(NCH))
            elif mode=='static':pass
        truth[t]=ch
    return truth

def run_case(truth,obs,T,policy):
    rng=np.random.default_rng(4567+len(truth))
    M=len(T);n=NCH;Pd=.995;Pfa=.08
    share=0 if policy=='bayes' else .01 if '01' in policy else .03
    sw='switch' in policy
    beliefs=np.ones((M,n))/n;weights=np.ones(M)/M
    joint=bel  = beliefs*weights[:,None]
    hits=np.zeros(len(truth),dtype=float)
    for t in range(len(truth)):
        if sw:
            mixed=(1-share)*joint+(share/M)*np.tile(joint.sum(axis=0),(M,1))
            joint=np.einsum('mi,mij->mj',mixed,T)
            posterior=joint.sum(axis=0)
        else:
            beliefs=np.einsum('mi,mij->mj',beliefs,T)
            posterior=weights@beliefs
        ch=int(np.argmax(posterior))
        z=obs[t,ch]
        hits[t]=int(z and truth[t]==ch)
        like=np.full(n,Pfa if z else 1-Pfa)
        like[ch]=Pd if z else 1-Pd
        if sw:
            joint*=like
            joint/=joint.sum()
        else:
            evidence=(beliefs*like).sum(axis=1)
            beliefs=beliefs*like/evidence[:,None]
            weights=(1-share)*weights+share/M
            weights=weights*evidence
            weights/=weights.sum()
    midpoint=len(truth)//2
    return float(hits[:midpoint].mean()),float(hits[midpoint:midpoint+midpoint//2].mean()),float(hits[midpoint+midpoint//2:].mean())

def main():
    T=model_bank()
    modes=['ring_to_static','reverse_to_ring','static_to_reverse','ring_to_iid']
    policies=['bayes','weight01','weight03','switch01','switch03']
    lines=['scenario,policy,preYield,earlyPostYield,latePostYield,meanPostYield']
    for mode in modes:
        acc={p:[] for p in policies}
        for k in range(90):
            rng=np.random.default_rng(41400+k*13+1000*modes.index(mode))
            truth=draw_truth(rng,mode)
            obs=rng.random((len(truth),NCH))<.08
            obs[np.arange(len(truth)),truth]=rng.random(len(truth))<.995
            for p in policies:acc[p].append(run_case(truth,obs,T,p))
        print(mode)
        for policy in policies:
            v=np.array(acc[policy]);means=v.mean(axis=0)
            print(f'  {policy:<11} pre {means[0]:.3f}, early {means[1]:.3f}, late {means[2]:.3f}')
            lines.append(f'{mode},{policy},{means[0]:.6f},{means[1]:.6f},{means[2]:.6f},{v[:,1:].mean():.6f}')
    path=Path(__file__).with_name('reference_regime_switch_summary.csv')
    path.write_text('\n'.join(lines)+'\n')
    print('Independent abstract detector ONLY. Saved',path)

if __name__=='__main__':main()
