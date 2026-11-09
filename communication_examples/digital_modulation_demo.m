% DIGITAL_MODULATION_DEMO Ideal matched-symbol complex AWGN experiment.
% Run: run('communication_examples/digital_modulation_demo.m')
% Base MATLAB R2016b+; no Communications Toolbox functions required.
% Es=mean(abs(constellation).^2)=1. k=log2(M); Eb=Es/k for raw uncoded bits.
% gamma_b=10^(EbN0dB/10); N0=1/(k*gamma_b).
% n=sqrt(N0/2)*(randn+j*randn), so total complex variance E|n|^2=N0.
% Perfect carrier/timing, flat unit channel, no ISI/FEC/fading/oversampling.
% This is NOT a measured radio, a full waveform simulation, or standard modem.
rng(112,'twister');
labelsB = [0;1]; constellationB = [1;-1]; % 0 positive; 1 negative
labelsQ = [0 0;0 1;1 0;1 1];
constellationQ = ((1-2*labelsQ(:,1))+1j*(1-2*labelsQ(:,2)))/sqrt(2);
labels16 = double(dec2bin((0:15)',4)-'0');
axisLookup = [-3 -1 3 1]; % binary pair index 00,01,10,11 -> Gray amplitudes
I16 = reshape(axisLookup(2*labels16(:,1)+labels16(:,2)+1),[],1);
Q16 = reshape(axisLookup(2*labels16(:,3)+labels16(:,4)+1),[],1);
raw16 = I16+1j*Q16;
assert(abs(mean(abs(raw16).^2)-10)<1e-12);
constellation16 = raw16/sqrt(10);
constellations = {constellationB,constellationQ,constellation16};
labels = {labelsB,labelsQ,labels16}; modeNames = {'BPSK','Gray QPSK','Gray 16-QAM'};
for m = 1:3
    C = constellations{m}; lab = labels{m};
    assert(abs(mean(abs(C).^2)-1)<1e-12);
    % All noiseless labels must round-trip; no empirical-BER equality assertion.
    assert(isequal(nearestPoint(C,C),(1:numel(C))'));
    assert(isequal(mapBits(reshape(lab.',[],1),lab,C),C));
end
% Explicit numerical mapping assertions use chapter conventions.
exampleBits = [1;0;1;1;0;0;1;0];
assert(isequal(mapBits(exampleBits,labelsB,constellationB),[-1;1;-1;-1;1;1;-1;1]));
expectedQ = [-1+1j;-1-1j;1+1j;-1+1j]/sqrt(2);
assert(max(abs(mapBits(exampleBits,labelsQ,constellationQ)-expectedQ))<1e-12);
assert(abs(mapBits([1;0;0;1],labels16,constellation16)-(3-1j)/sqrt(10))<1e-12);

%% Constellations at a common Eb/N0, with mode-dependent complex noise variance.
EbN0showdB = 10; gammaShow = 10^(EbN0showdB/10); Nshow = 4000;
figure('Name','Normalized constellations with complex AWGN');
for m = 1:3
    C=constellations{m}; lab=labels{m}; k=size(lab,2);
    txIndex=randi(numel(C),Nshow,1); tx=C(txIndex);
    N0=1/(k*gammaShow); sigma=sqrt(N0/2);
    rx=tx+sigma*(randn(size(tx))+1j*randn(size(tx)));
    detected=nearestPoint(rx,C);
    ser=mean(detected~=txIndex);
    fprintf('%s: Es=1, k=%d, Eb/N0=%g dB, N0=%g, observed SER=%g (%d symbols)\n', ...
        modeNames{m},k,EbN0showdB,N0,ser,Nshow);
    subplot(1,3,m);
    plot(real(rx),imag(rx),'.','Color',[0.65 0.75 0.9]); hold on;
    plot(real(C),imag(C),'kx','LineWidth',1.5,'MarkerSize',9);
    axis equal; grid on; xlim([-1.8 1.8]); ylim([-1.8 1.8]);
    xlabel('In-phase coordinate'); ylabel('Quadrature coordinate');
    title(sprintf('%s: Eb/N0 = %g dB',modeNames{m},EbN0showdB));
    legend('Noisy decision statistics','Ideal points');
end

%% BER curves: same number of transmitted bits for BPSK and QPSK.
Nbits=400000; EbN0dB=0:2:10; gamma=10.^(EbN0dB/10);
ber=zeros(2,numel(gamma)); errors=ber;
for m=1:2
    C=constellations{m}; lab=labels{m}; k=size(lab,2);
    txBits=double(rand(Nbits,1)>=0.5);
    tx=mapBits(txBits,lab,C);
    for g=1:numel(gamma)
        N0=1/(k*gamma(g)); sigma=sqrt(N0/2);
        noise=sigma*(randn(size(tx))+1j*randn(size(tx)));
        rx=tx+noise;
        % Actual nearest-point detection; labels use row order consistently.
        decisions=nearestPoint(rx,C);
        rxBits=reshape(lab(decisions,:).',[],1);
        errors(m,g)=sum(rxBits~=txBits); ber(m,g)=errors(m,g)/Nbits;
        % The analytic sign slicers must agree with minimum-distance decisions.
        if m==1
            assert(isequal(rxBits,double(real(rx)<0)));
        else
            signBits=[double(real(rx)<0) double(imag(rx)<0)];
            assert(isequal(rxBits,reshape(signBits.',[],1)));
        end
        fprintf('%s Eb/N0=%2g dB: %d / %d bit errors, BER estimate %.8g\n', ...
            modeNames{m},EbN0dB(g),errors(m,g),Nbits,ber(m,g));
    end
end
theory=0.5*erfc(sqrt(gamma));
theory10dB=0.5*erfc(sqrt(10));
assert(abs(theory10dB-3.8721082155e-6)<1e-15);
fprintf('Analytic coherent BPSK / Gray QPSK BER at 10 dB: %.12g\n',theory10dB);
figure('Name','Uncoded BPSK and Gray QPSK BER in ideal AWGN');
semilogy(EbN0dB,theory,'k-','LineWidth',1.4); hold on;
styles={'bo--','rs--'};
for m=1:2
    curve=ber(m,:); curve(errors(m,:)==0)=NaN; % zero errors is not zero probability
    semilogy(EbN0dB,curve,styles{m},'LineWidth',1.1);
end
grid on; xlabel('Eb/N0 (dB) for transmitted uncoded bits'); ylabel('Bit error probability / estimate');
legend('Analytic BPSK = Gray QPSK','BPSK finite record','QPSK finite record','Location','southwest');
title(sprintf('%d bits per point: sparse errors give uncertain low-BER estimates',Nbits));
% Exact one-sided 95%% upper confidence limit after zero errors in N trials.
zeroBound=-expm1(log(0.05)/Nbits);
for m=1:2
    noErrors=(errors(m,:)==0);
    if any(noErrors)
        semilogy(EbN0dB(noErrors),zeroBound*ones(1,sum(noErrors)),'kv', ...
            'HandleVisibility','off');
        fprintf('%s: zero-error points have one-sided 95%% upper bound %.8g, not proven zero BER.\n', ...
            modeNames{m},zeroBound);
    end
end
% At 10 dB, expected count is only ~1.55: do not assert empirical agreement.
fprintf('Expected errors at 10 dB in this bit count: %.6f\n',Nbits*theory10dB);
fprintf('Mappings, normalization and detector checks pass if execution reaches here.\n');

function symbols=mapBits(bits,labelTable,C)
    k=size(labelTable,2); assert(mod(numel(bits),k)==0);
    groups=reshape(bits,k,[]).';
    % Tables in this demo are binary-index ordered, including Gray amplitude maps.
    weights=2.^(k-1:-1:0); index=groups*weights.'+1;
    assert(isequal(labelTable,double(dec2bin((0:numel(C)-1)',k)-'0')));
    symbols=C(index);
end

function index=nearestPoint(rx,C)
    % Bound temporary storage: distance matrix has <=8192 rows and M columns.
    rx=rx(:); points=reshape(C,1,[]); index=zeros(numel(rx),1);
    for first=1:8192:numel(rx)
        ii=first:min(first+8191,numel(rx));
        distances=abs(bsxfun(@minus,rx(ii),points)).^2;
        [~,index(ii)]=min(distances,[],2); % exact ties select first table entry
    end
end
