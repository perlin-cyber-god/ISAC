function x = pf_e2e_generate_record(Fs,sigma2,N,active,cls,snrDb,freqHz)
% Deterministic given RNG state; source parameters are used only by environment.
x=sqrt(sigma2/2)*(randn(N,1)+1j*randn(N,1));
if ~active,return;end
sigDuration=1.05e-3; nSig=round(sigDuration*Fs); i0=round(0.20e-3*Fs)+1;
assert(nSig>0 && nSig<=N && N<=ceil(Fs*0.10), ...
    'PolarFire:UnsafeRecordSize','Invalid IQ record or signal duration');
switch cls
    case 1
        s=make_wifi_like(Fs,sigDuration,300e3,snrDb,sigma2);
    case 2
        s=make_hopping_tone(Fs,sigDuration,freqHz,snrDb,sigma2);
    case 3
        s=make_drone_ctrl_like(Fs,sigDuration,freqHz,5e3,snrDb,sigma2);
end
assert(numel(s)==nSig,'PolarFire:WrongWaveformLength', ...
    'Waveform generator returned %d samples, expected %d. Check duration units!',numel(s),nSig);
nPut=min(numel(s),N-i0+1);
x(i0:i0+nPut-1)=x(i0:i0+nPut-1)+s(1:nPut);
end
