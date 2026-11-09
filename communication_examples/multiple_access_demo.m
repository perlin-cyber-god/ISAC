% MULTIPLE_ACCESS_DEMO Educational allocations, CDMA, OFDM and MU-MIMO.
% Run: run('communication_examples/multiple_access_demo.m')
% Base MATLAB R2016b+ (implicit expansion), no toolboxes. Simplified models, NOT LTE/NR implementations.
% No RF, noisy synchronization, measured antennas, BER or scheduler optimization.
rng(115,'twister');
colors = lines(4);

%% 1. FDMA allocation: four 200 kHz bands and three 50 kHz guards.
width_kHz = 200; guard_kHz = 50; starts_kHz = (0:3)*250;
span_kHz = 4*width_kHz+3*guard_kHz;
assert(span_kHz==950);
figure('Name','FDMA frequency allocation'); hold on;
for u=1:4
    rectangle('Position',[starts_kHz(u),0,width_kHz,1], ...
        'FaceColor',colors(u,:),'EdgeColor','k');
    text(starts_kHz(u)+100,0.5,sprintf('User %d',u), ...
        'HorizontalAlignment','center');
end
xlim([0 span_kHz]); ylim([0 1.2]);
xlabel('Frequency relative to allocation lower edge (kHz)');
ylabel('Allocation indicator (not PSD)');
title('FDMA: white gaps are 50 kHz internal guards; no edge guards');

%% 2. TDMA: eight 1 ms slots, each with 0.9 ms data and 0.1 ms nondata.
Nslots=8; Tslot=1e-3; Tnondata=0.1e-3; Tframe=Nslots*Tslot;
Ddata=(Tslot-Tnondata)/Tframe; Rburst=1e6;
assert(abs(Ddata-0.1125)<1e-14);
assert(abs(Ddata*Rburst-112500)<1e-8);
figure('Name','TDMA time allocation'); hold on;
for u=1:Nslots
    rectangle('Position',[(u-1)*Tslot*1e3,0, ...
        (Tslot-Tnondata)*1e3,1], ...
        'FaceColor',colors(mod(u-1,4)+1,:),'EdgeColor','k');
    text((u-0.55)*Tslot*1e3,0.5,sprintf('U%d',u), ...
        'HorizontalAlignment','center');
end
xlim([0 Tframe*1e3]); ylim([0 1.2]);
xlabel('Time within frame (ms)'); ylabel('Slot allocation indicator');
title('Eight users; white 0.1 ms gaps include assumed nondata allowance');

%% 3. CDMA: chips sampled once per chip, exactly aligned unit-gain channel.
codes=[1 1 -1 -1; 1 -1 1 -1]; L=size(codes,2);
assert(isequal(codes*codes.',L*eye(2)));
data=[1 -1]; chips=data.' .* codes; received=sum(chips,1);
assert(isequal(received,[0 2 -2 0]));
recovered=received*codes.'/L;
assert(isequal(recovered,data));
for a=[-1 1]
    for b=[-1 1]
        bits=[a b]; r=bits*codes;
        assert(isequal(r*codes.'/L,bits));
    end
end
figure('Name','Synchronous two-user CDMA');
traces=[chips; received];
for k=1:3
    subplot(3,1,k);
    stairs(0:L,[traces(k,:),traces(k,end)],'LineWidth',1.5);
    xlim([0 L]); ylim([-2.5 2.5]); grid on;
    xlabel('Chip interval index'); ylabel('Chip amplitude');
    if k<3
        title(sprintf('User %d transmitted chips',k));
    else
        title('Received sum [0, 2, -2, 0]; despread signs [+1, -1]');
    end
end

%% 4. Conceptual OFDMA grid: rows in FFTSHIFT frequency order.
N=64; Ng=16; Fs=960000; Nsym=8;
Tu=N/Fs; Tcp=Ng/Fs; spacing=Fs/N;
assert(spacing==15000 && abs(N/(N+Ng)-0.8)<1e-14);
assert(abs(10*2*0.75/(Tu+Tcp)-180000)<1e-8);
userRows={9:20,21:32,34:45,46:57}; % four 12-bin groups; DC row 33 unused
allocation=zeros(N,Nsym); pilots=false(N,Nsym); Xcenter=zeros(N,Nsym);
for u=1:4
    rows=userRows{u}; allocation(rows,:)=u;
    pilotRows=rows([1 7]); pilots(pilotRows,:)=true;
    % Independent normalized QPSK symbols: E|s|^2=1.
    Xcenter(rows,:)=(2*randi([0 1],12,Nsym)-1 + ...
        1j*(2*randi([0 1],12,Nsym)-1))/sqrt(2);
    Xcenter(pilotRows,:)=1; % known pilots, not a channel-estimation algorithm
end
assert(all(Xcenter(33,:)==0));
figure('Name','Conceptual OFDMA user grid');
imagesc(0:Nsym-1,-N/2:N/2-1,allocation); axis xy;
colormap(gca,[1 1 1; colors]); caxis([-0.5 4.5]);
cb=colorbar; cb.Ticks=0:4; cb.Label.String='0 null; 1-4 user ID';
hold on; [pr,pc]=find(pilots);
plot(pc-1,pr-1-N/2,'k.','MarkerSize',8);
xlabel('OFDM symbol interval index'); ylabel('Centered subcarrier index');
title('Conceptual scheduling grid; black dots are known pilots');

% Separate noiseless OFDM block test. Unit transforms preserve energy.
% Channel taps occur at 0, 1 and 2 samples. Prefix exceeds its 2-sample memory.
h=[1 0.2 0.1j]; assert(Ng>=numel(h)-1);
H=fft(h,N).'; assert(min(abs(H))>0.1);
maxBinError=0;
for m=1:Nsym
    X=ifftshift(Xcenter(:,m)); % centered grid -> MATLAB FFT bin order
    x=sqrt(N)*ifft(X);
    assert(abs(sum(abs(x).^2)-sum(abs(X).^2))<1e-10);
    tx=[x(end-Ng+1:end);x];
    channelOut=conv(tx,h(:));
    useful=channelOut(Ng+(1:N)); % discard prefix; correct circular window
    Y=fft(useful)/sqrt(N);
    Xhat=Y./H; % exact known channel; no estimated pilots or channel noise
    maxBinError=max(maxBinError,max(abs(Xhat-X)));
end
assert(maxBinError<1e-11);

%% 5. Multiuser MIMO downlink, two transmit ports and two one-antenna users.
% H rows are complete user channels; conjugation occurs in the precoder.
Hmu=[1 0.3j; 0.2 1]; K=2;
assert(rank(Hmu)==K);
W0=Hmu'/(Hmu*Hmu'); % ' is conjugate transpose; right division avoids inv()
assert(norm(Hmu*W0-eye(K),'fro')<1e-12);
Ptx=2; beta=sqrt(Ptx/norm(W0,'fro')^2); W=beta*W0;
assert(abs(norm(W,'fro')^2-Ptx)<1e-12);
s=[(1+1j);(-1+1j)]/sqrt(2);
x=W*s; y=Hmu*x; shat=y/beta;
assert(norm(shat-s)<1e-12);
% Average power is Ptx for independent unit-energy streams; a particular
% symbol vector need NOT have instantaneous energy exactly Ptx.
Hnear=[1 1;1 1.01];
Wnear=Hnear'/(Hnear*Hnear');
assert(norm(Wnear,'fro')>norm(W0,'fro'));
figure('Name','Ideal multiuser MIMO symbol recovery');
plot(real(s),imag(s),'bo','MarkerSize',10); hold on;
plot(real(shat),imag(shat),'r+','MarkerSize',10); grid on; axis equal;
xlabel('In-phase component'); ylabel('Quadrature component');
legend('Transmitted user symbols','Recovered symbols','Location','best');
title('Known full-rank channel, normalized zero forcing; no noise');
fprintf('CDMA recovered signs: [%g %g]\n',recovered);
fprintf('OFDM max equalized bin error: %.3g\n',maxBinError);
fprintf('MIMO symbol error norm: %.3g; normalized gain beta: %.6g\n', ...
    norm(shat-s),beta);
