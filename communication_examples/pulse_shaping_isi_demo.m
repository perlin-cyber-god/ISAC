% PULSE_SHAPING_ISI_DEMO Educational, finite-FIR, real baseband pulse link.
% Run: run('communication_examples/pulse_shaping_isi_demo.m') from project root.
% Base MATLAB R2016b+; no rcosdesign/upfirdn/eyediagram or toolbox dependency.
% Normalized symbol amplitudes +/-1; discrete RRC taps have sum(abs(h).^2)=1.
% Full convolutions flush tails. Known timing is supplied, NOT recovered.
% No hardware, spectral-mask, BER, DFE, jitter or converter-conformance claim.

Rs = 1e6; T = 1/Rs; L = 8; Fs = L*Rs;
span = 16; alphas = [0 0.25 0.5 1]; alpha = 0.25;
rng(111,'twister'); Nsym = 4096;
bits = double(rand(1,Nsym)>=0.5); symbols = 2*bits-1;
u = zeros(1,(Nsym-1)*L+1); u(1:L:end) = symbols;
% Sixteen-symbol span means 129 taps at L=8, not sixteen samples.
h = rrcTaps(alpha,span,L); hMF = conj(fliplr(h));
Nh = numel(h); delayEach = (Nh-1)/2; D = 2*delayEach;
assert(mod(D,L)==0 && D==128);
assert(abs(sum(abs(h).^2)-1)<1e-12);
assert(max(abs(h-fliplr(h)))<1e-12);
sampleIndex = 1+D+(0:Nsym-1)*L; % MATLAB one-based indices
% Exclude symbols near both record boundaries, including eye trace neighbors.
guard = span+2; validSymbols = (guard+1):(Nsym-guard);
centers = sampleIndex(validSymbols);
fprintf('Rs %.3f Msym/s, Fs %.3f Msamples/s; %d taps per RRC\n',Rs/1e6,Fs/1e6,Nh);
fprintf('Pair delay %d samples = %g symbols = %.3f us\n',D,D/L,D/Fs*1e6);

%% 1. A physical low-pass model rounds a rectangle and leaves a tail.
pRect = ones(1,L); poleLP = exp(-1/(0.3*L));
hLP = (1-poleLP)*poleLP.^(0:5*L);
spreadRect = conv(pRect,hLP);
figure('Name','Rectangular pulse spreading');
stairs((0:L)/L,[pRect 0],'k--','LineWidth',1.2); hold on;
plot((0:numel(spreadRect)-1)/L,spreadRect,'b','LineWidth',1.3);
grid on; xlabel('Time / T'); ylabel('Normalized amplitude');
title('Illustrative causal low-pass: finite rise time and tail beyond one symbol');
legend('Ideal sampled rectangle','Rectangle convolved with low-pass impulse');

%% 2. Analytic raised-cosine spectra and time pulses, including singular limits.
fNorm = linspace(-1.2,1.2,2401); timeNorm = linspace(-6,6,2401);
figure('Name','Raised-cosine roll-off comparison');
subplot(2,1,1); hold on;
for a = alphas
    plot(fNorm,rcSpectrum(fNorm,a),'LineWidth',1.1);
end
grid on; xlabel('Frequency / Rs'); ylabel('Grc(f) / T');
title('Two-sided RC support: one-sided edge B/Rs = (1+alpha)/2');
legend('alpha=0','alpha=0.25','alpha=0.5','alpha=1');
subplot(2,1,2); hold on;
for a = alphas
    plot(timeNorm,rcPulse(timeNorm,a),'LineWidth',1.1);
end
grid on; xlabel('Time / T'); ylabel('Unit-center RC pulse');
title('Overlapping pulses with zeros at other integer symbol times');
legend('alpha=0','alpha=0.25','alpha=0.5','alpha=1');
assert(abs(rcPulse(0.5,1)-0.5)<1e-12);
fprintf('RC bandwidths at Rs=1 Msym/s (one-sided MHz): ');
fprintf('%.3f ',(1+alphas)*Rs/2e6); fprintf('\n');

%% 3. Finite RRC pair: impulse response, symbol-grid residual and exact delay.
combined = conv(h,hMF);
assert(abs(combined(D+1)-1)<1e-12);
combinedTime = ((0:numel(combined)-1)-D)/L;
hTime = ((0:Nh-1)-delayEach)/L;
figure('Name','Finite RRC and matched-pair impulse response');
subplot(2,1,1); plot(hTime,sqrt(L)*h,'b'); grid on;
xlabel('Time relative to center / T'); ylabel('sqrt(L) times tap value');
title('Finite transmit RRC: energy normalization is not unit peak');
subplot(2,1,2);
plot(combinedTime,combined,'b',combinedTime,rcPulse(combinedTime,alpha),'r--'); hold on;
stem(combinedTime(1:L:end),combined(1:L:end),'k','filled');
xlim([-5 5]); grid on; xlabel('Time relative to pair center / T');
ylabel('Overall pulse amplitude');
title('Finite matched pair approximates RC; sample at pair delay');
legend('Finite RRC pair','Ideal RC','Symbol-grid samples');
offCenter = combined(1:L:end); offCenter(span+1) = [];
fprintf('Finite pair maximum off-center grid magnitude: %.6g\n',max(abs(offCenter)));

%% 4. Roll-off effects with a flat channel and no noise.
figure('Name','Noiseless matched-filter eyes by roll-off');
for k = 1:numel(alphas)
    ha = rrcTaps(alphas(k),span,L);
    ca = conv(ha,conj(fliplr(ha)));
    yr = conv(u,ca);
    assert(numel(ha)==Nh && abs(ca(D+1)-1)<1e-12);
    samples = yr(sampleIndex);
    err = samples(validSymbols)-symbols(validSymbols);
    fprintf('alpha %.2f, finite-pair aligned RMS error %.6g\n', ...
        alphas(k),sqrt(mean(abs(err).^2)));
    subplot(2,2,k); overlayEye(yr,centers,L,200,2.5);
    title(sprintf('alpha %.2f; no channel distortion/noise',alphas(k)));
end

%% 5. Echo channels with one WHOLE SYMBOL delay, plus separate white sample noise.
tx = conv(u,h);
yBase = conv(tx,hMF); baseSamples = yBase(sampleIndex);
baseRms = sqrt(mean((baseSamples(validSymbols)-symbols(validSymbols)).^2));
assert(baseRms<0.02,'Unexpected finite-pair baseline ISI or alignment error.');
betas = [0 0.3 0.7 1.2]; sigmaSample = 0.06;
% All channels have L+1 taps (including trailing zeros for beta=0), so use the
% same input-noise realization/length for controlled comparisons.
noise = sigmaSample*randn(1,numel(tx)+L);
yClean = cell(size(betas)); yNoisy = yClean;
cleanSamples = zeros(numel(betas),Nsym); noisySamples = cleanSamples;
figure('Name','Echo impulse responses');
for k = 1:numel(betas)
    hc = [1 zeros(1,L-1) betas(k)];
    subplot(2,2,k); stem((0:L)/L,hc,'filled'); grid on;
    xlabel('Delay / T'); ylabel('Channel tap');
    title(sprintf('Direct path + %.1f echo at delay T',betas(k)));
end
for k = 1:numel(betas)
    hc = [1 zeros(1,L-1) betas(k)];
    chOut = conv(tx,hc);
    yClean{k} = conv(chOut,hMF);
    yNoisy{k} = conv(chOut+noise,hMF);
    % Check channel delay and convolution against the independent echo identity.
    predicted = [yBase zeros(1,L)]+betas(k)*[zeros(1,L) yBase];
    assert(max(abs(yClean{k}-predicted))<1e-11);
    cleanSamples(k,:) = yClean{k}(sampleIndex);
    noisySamples(k,:) = yNoisy{k}(sampleIndex);
    err = cleanSamples(k,validSymbols)-symbols(validSymbols);
    mismatches = sum((noisySamples(k,validSymbols)>=0)~=bits(validSymbols));
    fprintf('echo beta %.1f: noiseless RMS %.6g; noisy mismatches %d/%d\n', ...
        betas(k),sqrt(mean(err.^2)),mismatches,numel(validSymbols));
end
figure('Name','Noiseless eye closure from increasing echo');
for k = 1:numel(betas)
    subplot(2,2,k); overlayEye(yClean{k},centers,L,200,3);
    title(sprintf('beta %.1f; fixed leading-path phase; no noise',betas(k)));
end
figure('Name','Echo and white sample-noise eyes');
for k = 1:numel(betas)
    subplot(2,2,k); overlayEye(yNoisy{k},centers,L,200,3);
    title(sprintf('beta %.1f; input sample-noise sigma %.2f',betas(k),sigmaSample));
end

%% 6. Stable inverse on SYMBOL-RATE samples for beta=0.3 only.
% H_eq(z)=1/(1+0.3*z^-1), not an inverse for the beta=1.2 channel.
% Finite-RRC residuals remain, and the first inverse state is declared zero.
selectedBeta = 2;
eqClean = filter(1,[1 0.3],cleanSamples(selectedBeta,:));
eqNoisy = filter(1,[1 0.3],noisySamples(selectedBeta,:));
assert(max(abs(eqClean(validSymbols)-baseSamples(validSymbols)))<1e-9);
eqError = eqClean(validSymbols)-symbols(validSymbols);
eqNoisyError = eqNoisy(validSymbols)-symbols(validSymbols);
fprintf('beta 0.3 inverse: clean RMS %.6g; noisy RMS %.6g (finite record only)\n', ...
    sqrt(mean(eqError.^2)),sqrt(mean(eqNoisyError.^2)));
view = validSymbols(1:48);
figure('Name','Aligned symbol decisions and linear inverse');
subplot(2,1,1); stem(view-1,symbols(view),'k','filled'); hold on;
plot(view-1,cleanSamples(selectedBeta,view),'bo',view-1,eqClean(view),'rx');
grid on; xlabel('Original symbol index k'); ylabel('Normalized sample');
title('Noiseless: beta=0.3 channel vs inverse (known delay removed)');
legend('Transmitted symbols','Before inverse','After inverse');
subplot(2,1,2); plot(view-1,noisySamples(selectedBeta,view),'bo-', ...
    view-1,eqNoisy(view),'rx-',view-1,symbols(view),'k.');
grid on; xlabel('Original symbol index k'); ylabel('Normalized sample');
title('Noisy: inverse reduces echo but filters/amplifies some noise');
legend('Before inverse','After inverse','Reference symbols');
% Exact four-symbol worked example, separate from truncated pulse shaping.
aSmall = [1 -1 1 1]; vSmall = filter([1 0.3],1,aSmall);
assert(max(abs(vSmall-[1 -0.7 0.7 1.3]))<1e-12);
assert(max(abs(filter(1,[1 0.3],vSmall)-aSmall))<1e-12);
fprintf('Assertions passed if execution reaches here; no CDR, jitter or hardware simulation.\n');

%% Local functions: analytic normalized formulas and toolbox-free eye overlays.
function h = rrcTaps(alpha,span,L)
    assert(alpha>=0 && alpha<=1 && span>0 && L>1);
    assert(mod(span*L,2)==0);
    u = (-span*L/2:span*L/2)/L;
    if alpha==0
        q = normalizedSinc(u);
    else
        q = zeros(size(u)); zero = abs(u)<1e-12;
        singular = abs(abs(u)-1/(4*alpha))<1e-10;
        regular = ~(zero|singular); v = u(regular);
        q(regular) = (sin(pi*(1-alpha)*v)+4*alpha*v.*cos(pi*(1+alpha)*v)) ...
            ./(pi*v.*(1-(4*alpha*v).^2));
        q(zero) = 1+alpha*(4/pi-1);
        q(singular) = alpha/sqrt(2)*((1+2/pi)*sin(pi/(4*alpha)) ...
            +(1-2/pi)*cos(pi/(4*alpha)));
    end
    h = q/sqrt(sum(abs(q).^2));
    assert(all(isfinite(h)));
end

function g = rcPulse(u,alpha)
    if alpha==0, g=normalizedSinc(u); return; end
    singular = abs(abs(u)-1/(2*alpha))<1e-10;
    regular = ~singular; g = zeros(size(u)); v = u(regular);
    g(regular) = normalizedSinc(v).*cos(pi*alpha*v)./(1-(2*alpha*v).^2);
    g(singular) = pi/4*normalizedSinc(1/(2*alpha));
end

function G = rcSpectrum(fNorm,alpha)
    x = abs(fNorm); G = zeros(size(x));
    if alpha==0
        G(x<0.5)=1; G(abs(x-0.5)<1e-12)=0.5; return;
    end
    b=(1-alpha)/2; c=(1+alpha)/2;
    G(x<=b)=1; transition = (x>b & x<=c);
    G(transition)=0.5*(1+cos(pi/alpha*(x(transition)-b)));
end

function overlayEye(y,centers,L,maxTraces,yMax)
    % Each column spans two symbols, with a valid decision sample at tau=0.
    pick = centers(1:min(maxTraces,numel(centers)));
    segments = zeros(2*L+1,numel(pick));
    for k = 1:numel(pick)
        assert(pick(k)-L>=1 && pick(k)+L<=numel(y));
        segments(:,k)=y(pick(k)+(-L:L)).';
    end
    plot((-L:L)/L,segments,'Color',[0.15 0.4 0.8]); hold on;
    plot([0 0],[-yMax yMax],'k--');
    xlim([-1 1]); ylim([-yMax yMax]); grid on;
    xlabel('Relative time / T (decision at 0)'); ylabel('Normalized amplitude');
end

function y = normalizedSinc(x)
    y=ones(size(x)); nz=(x~=0);
    y(nz)=sin(pi*x(nz))./(pi*x(nz));
end
