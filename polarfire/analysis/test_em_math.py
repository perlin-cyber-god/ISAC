#!/usr/bin/env python3
"""Numerical cross-check of MATLAB em_stream_transition_v2 E-step against
explicit enumeration of every state and identity-vs-jump latent choice.
This is an independent mathematical test, NOT MATLAB execution.
"""
from itertools import product
import numpy as np

T=np.array([[.3,.6,.1],[.2,.1,.7],[.5,.3,.2]])
a=np.array([.7,1.,.6]);ch=np.array([0,2,1]);det=np.array([True,False,True]);pd=.91;pfa=.08
N=len(ch);n=len(T)
L=np.full((N,n),pfa);L[~det,:]=1-pfa
L[np.arange(N),ch]=np.where(det,pd,1-pd)

def forward_backward_counts():
    prev=np.full(n,1/n);prevA=np.empty((N,n));c=np.empty(N)
    for k in range(N):
        prevA[k]=prev
        x=((1-a[k])*prev+a[k]*prev@T)*L[k]
        c[k]=x.sum();prev=x/c[k]
    beta=np.ones((N,n))
    for k in reversed(range(N-1)):
        v=L[k+1]*beta[k+1]
        beta[k]=((1-a[k+1])*v+a[k+1]*T@v)/c[k+1]
    LB=(L*beta)/c[:,None]
    return T*((prevA*a[:,None]).T@LB)

def brute_counts():
    counts=np.zeros((n,n));z=0.
    for state in product(range(n), repeat=N+1):
        for jump in product((False,True), repeat=N):
            w=1/n
            for k in range(N):
                i=state[k];j=state[k+1]
                tr=a[k]*T[i,j] if jump[k] else (1-a[k])*(i==j)
                w*=tr*L[k,j]
            z+=w
            for k in range(N):
                if jump[k]:counts[state[k],state[k+1]]+=w
    return counts/z
A=forward_backward_counts();B=brute_counts()
assert np.allclose(A,B,atol=1e-12),f'EM E-step differs: {np.max(np.abs(A-B))}'
print(f'PASS: exact enumeration of {n**(N+1)*2**N} latent Markov paths; max error {np.max(np.abs(A-B)):.2e}.')
