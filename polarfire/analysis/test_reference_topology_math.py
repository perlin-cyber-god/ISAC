"""Exact 3-state / 3-step enumeration, independent of the MATLAB source."""
import itertools
import numpy as np

def check():
  from reference_topology_audit import bank
  mat,_=bank();mat=mat[:,:3,:3]  # use standalone doubly stochastic 3-channel models instead below
  eye=np.eye(3)
  mat=np.array([eye, np.full((3,3),1/3), .28*eye+.72*np.roll(eye,1,axis=1)])
  obs=[(0,True),(2,False),(1,True)]
  pdet=.93;pfa=.08
  b=np.ones((3,3))/3;w=np.ones(3)/3
  for t,(ch,det) in enumerate(obs):
    b=np.einsum('mi,mij->mj',b,mat) if t else b
    L=np.full(3,pfa if det else 1-pfa)
    L[ch]=pdet if det else 1-pdet
    z=(b*L).sum(axis=1)
    b=b*L/z[:,None]
    w=w*z;w/=w.sum()
  ev=[];expected=[]
  Lseq=[]
  for ch,det in obs:
    L=np.full(3,pfa if det else 1-pfa)
    L[ch]=pdet if det else 1-pdet
    Lseq.append(L)
  for m in range(3):
    z=0.;last=np.zeros(3)
    for a,c,d in itertools.product(range(3),repeat=3):
      prob=(1/3)*mat[m,a,c]*mat[m,c,d]*Lseq[0][a]*Lseq[1][c]*Lseq[2][d]
      z+=prob;last[d]+=prob
    ev.append(z);expected.append(last/z)
  ev=np.asarray(ev);ev/=ev.sum()
  assert np.max(np.abs(ev-w))<1e-14
  assert np.max(np.abs(np.asarray(expected)-b))<1e-14
  print('PASS: independent HMM evidence and conditional-state posterior match brute force.')

if __name__=='__main__':check()
