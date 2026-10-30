"""Independent NumPy mathematical verification: no MATLAB execution.

Exact model-state HMM checked against explicit latent path enumeration,
and checked to reduce to fixed-model Bayes for switch probability zero.
"""
import numpy as np
from itertools import product


def filter_joint(joint, mats, share, chosen, hit, pd=.94, pfa=.07):
    m, n = joint.shape
    mixed=(1-share)*joint+(share/m)*np.tile(joint.sum(axis=0),(m,1))
    pred=np.einsum('mi,mij->mj',mixed,mats)
    likelihood=np.full(n,pfa if hit else 1-pfa)
    likelihood[chosen]=pd if hit else 1-pd
    post=pred*likelihood
    return post/post.sum()


def exhaustive(initial, mats, share, choices, hits, pd=.94, pfa=.07):
    m,n=initial.shape
    Smat=(1-share)*np.eye(m)+share/m
    end=np.zeros((m,n))
    for m0,x0,m1,x1,m2,x2 in product(range(m),range(n),repeat=1) if False else (
         (m0,x0,m1,x1,m2,x2) for m0 in range(m) for x0 in range(n)
         for m1 in range(m) for x1 in range(n)
         for m2 in range(m) for x2 in range(n)):
        l1=pd if x1==choices[0] and hits[0] else pfa if hits[0] else (1-pd if x1==choices[0] else 1-pfa)
        l2=pd if x2==choices[1] and hits[1] else pfa if hits[1] else (1-pd if x2==choices[1] else 1-pfa)
        end[m2,x2]+=initial[m0,x0]*Smat[m0,m1]*mats[m1,x0,x1]*l1*Smat[m1,m2]*mats[m2,x1,x2]*l2
    return end/end.sum()


def test_math():
    rng=np.random.default_rng(13)
    m=4;n=3
    mats=rng.random((m,n,n));mats/=mats.sum(axis=2,keepdims=True)
    joint=rng.random((m,n));joint/=joint.sum()
    for share in [0,.01,.12,.2]:
        a=filter_joint(joint,mats,share,0,True)
        a=filter_joint(a,mats,share,2,False)
        b=exhaustive(joint,mats,share,[0,2],[True,False])
        assert np.max(np.abs(a-b))<1e-14,(share,np.max(np.abs(a-b)))
    print('PASS: exact switching joint HMM = brute force latent enumeration, all tested shares')
    # shares=0: weights x conditional filter equals standard static model averaging
    weights=joint.sum(axis=1)
    cond=joint/weights[:,None]
    for hit,ch in [(True,0),(False,2),(True,1),(False,0),(True,2)]:
        z=np.einsum('mi,mij->mj',cond,mats)
        ll=np.full(n,.07 if hit else .93)
        ll[ch]=.94 if hit else .06
        evid=(z*ll).sum(axis=1)
        cond=z*ll/evid[:,None]
        weights=weights*evid/np.sum(weights*evid)
        joint=filter_joint(joint,mats,0,ch,hit)
        assert np.max(np.abs(joint-weights[:,None]*cond))<1e-13
    print('PASS: switch=0 reduces to independent model Bayes')

if __name__=='__main__':test_math()
