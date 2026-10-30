%% CHANGE-POINT PSD VERIFICATION -- exploratory, batch/noncausal
% Compares whole, midpoint split, and BLIND change-point split.
% No target timing, emitter labels or known noise-step position enters detection.
% This is a verification experiment, not a proposed streaming implementation.
rootCP=fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(rootCP)); run(fullfile(rootCP,'config.m'));
fsCP=Fs;nCP=4000;nfCP=512;hopCP=128;wCP=hann(nfCP);uCP=sum(wCP.^2);
fCP=((0:nfCP-1)'-nfCP/2)*fsCP/nfCP;bandCP=abs(fCP)<=350e3;
tCP=((0:floor((nCP-nfCP)/hopCP))*hopCP+nfCP/2)/fsCP;
methodsCP={'whole','midpoint','blind_change_point'};
condsCP={'white','step_25','step_50','step_75','colored_step_35'};
formsCP={'multitone','ofdm'};occsCP=[.25 .50 .75 .90 1];snrsCP=[0 6];
nCalCP=250;nNoiseCP=200;nSigCP=40;
calCP=zeros(nCalCP,3);
for j=1:nCalCP
 rng(991000+j,'twister');x=noise_cp_(nCP,sigma2,'white');P=psd_cp_(x,nfCP,hopCP,wCP,fsCP,uCP);
 for m=1:3, calCP(j,m)=max(score_cp_(P,bandCP,m));end
end
thresholdCP=prctile(calCP,99,1);
noiseAnyCP=zeros(numel(condsCP),3);noiseCountCP=zeros(numel(condsCP),3);
recallCP=zeros(numel(condsCP),3,2,numel(occsCP),2);
oneCP=zeros(size(recallCP));cpRateCP=zeros(numel(condsCP),2);
for c=1:numel(condsCP)
 for j=1:nNoiseCP
  rng(992000+c*10000+j,'twister');x=noise_cp_(nCP,sigma2,condsCP{c});P=psd_cp_(x,nfCP,hopCP,wCP,fsCP,uCP);
  [~,cpIdx]=score_cp_(P,bandCP,3);cpRateCP(c,1)=cpRateCP(c,1)+(cpIdx>0);
  for m=1:3
   sc=score_cp_(P,bandCP,m);sp=broadband_frame_spans(sc,thresholdCP(m),tCP,nfCP,fsCP,2);
   noiseAnyCP(c,m)=noiseAnyCP(c,m)+~isempty(sp);noiseCountCP(c,m)=noiseCountCP(c,m)+size(sp,1);
  end
 end
 for fw=1:2
  for oc=1:numel(occsCP)
   dur=round(nCP*occsCP(oc));
   for ss=1:numel(snrsCP)
    hit=zeros(1,3);one=zeros(1,3);
    for j=1:nSigCP
     rng(993000+c*100000+fw*10000+oc*1000+ss*100+j,'twister');
     x=noise_cp_(nCP,sigma2,condsCP{c});
     if dur==nCP, st=1;else,st=randi([1,nCP-dur+1]);end
     if fw==1, sig=make_wifi_like(fsCP,dur/fsCP,350e3,snrsCP(ss),sigma2);
     else, sig=ofdm_cp_(dur,snrsCP(ss),sigma2);end
     x(st:st+dur-1)=x(st:st+dur-1)+sig(:);
     P=psd_cp_(x,nfCP,hopCP,wCP,fsCP,uCP);
     [~,cpIdx]=score_cp_(P,bandCP,3);cpRateCP(c,2)=cpRateCP(c,2)+(cpIdx>0);
     t0=(st-1)/fsCP;t1=(st+dur-1)/fsCP;
     for m=1:3
      sc=score_cp_(P,bandCP,m);sp=broadband_frame_spans(sc,thresholdCP(m),tCP,nfCP,fsCP,2);
      if isempty(sp),nHit=0;else
       ov=max(0,min(sp(:,2),t1)-max(sp(:,1),t0));
       nHit=sum(ov>=max(.00015,.2*(t1-t0)));
      end
      hit(m)=hit(m)+(nHit>=1);one(m)=one(m)+(nHit==1);
     end
    end
    recallCP(c,:,fw,oc,ss)=100*hit/nSigCP;
    oneCP(c,:,fw,oc,ss)=100*one/nSigCP;
   end
  end
 end
 fprintf('Finished %s\n',condsCP{c});
end
noiseAnyCP=noiseAnyCP/nNoiseCP;noiseCountCP=noiseCountCP/nNoiseCP;
cpRateCP(:,1)=cpRateCP(:,1)/nNoiseCP;
cpRateCP(:,2)=cpRateCP(:,2)/(numel(formsCP)*numel(occsCP)*numel(snrsCP)*nSigCP);
fprintf('\n=== BLIND CHANGE-POINT PSD ABLATION (NONCAUSAL) ===\n');
fprintf('Cal %d; noise holdout %d/condition; target trials %d/point\n',nCalCP,nNoiseCP,nSigCP);
fprintf('Thresholds whole/mid/blind: %.4f %.4f %.4f\n',thresholdCP);
for c=1:numel(condsCP)
 fprintf('%-17s false P(any): %.3f %.3f %.3f | false candidates: %.3f %.3f %.3f | blind split noise %.2f signal %.2f\n',...
  condsCP{c},noiseAnyCP(c,:),noiseCountCP(c,:),cpRateCP(c,:));
 for fw=1:2
  for ss=1:2
   fprintf(' %s SNR %d occupancy ',formsCP{fw},snrsCP(ss));fprintf('%d ',round(100*occsCP));fprintf('\n');
   for m=1:3
    fprintf('  %-18s Pd:',methodsCP{m});fprintf(' %5.1f',squeeze(recallCP(c,m,fw,:,ss)));fprintf(' | one:');fprintf(' %5.1f',squeeze(oneCP(c,m,fw,:,ss)));fprintf('\n');
   end
  end
 end
end
fprintf('LIMITATIONS: time-only matching; all PSD estimators use complete-record samples.\n');
fprintf('Blind split may classify a real signal onset as a background change.\n');
fprintf('Step location is never supplied to detector; no emitter separation is claimed.\n');
outCP=fullfile(rootCP,'evaluation','change_point_psd_verification_results.mat');
save(outCP,'thresholdCP','calCP','noiseAnyCP','noiseCountCP','recallCP','oneCP','cpRateCP','condsCP','methodsCP','formsCP','occsCP','snrsCP','nCalCP','nNoiseCP','nSigCP');
fprintf('Saved %s\n',outCP);

function [score,split]=score_cp_(P,band,method)
 n=size(P,2);score=zeros(1,n);split=0;
 if method==1, parts={1:n};
 elseif method==2, parts={1:floor(n/2),floor(n/2)+1:n};
 else
  % Use a broadband frame-power trajectory ONLY, no oracle signal labels.
  tr=median(P,1);logtr=10*log10(max(tr,realmin));
  % Median-filter neighboring frames before detecting a step.
  sm=movmedian(logtr,3);kmin=6;kmax=n-6;
  if kmax>=kmin
   jump=zeros(1,n);
   for k=kmin:kmax
    jump(k)=abs(median(sm(k+1:min(n,k+4)))-median(sm(max(1,k-3):k)));
   end
   [peak,kbest]=max(jump);
   if peak>=2.0,split=kbest;end
  end
  if split>0,parts={1:split,split+1:n};else,parts={1:n};end
 end
 for z=1:numel(parts)
  cols=parts{z};q=prctile(P(:,cols),20,2);q=movmedian(q,9);
  q=max(q,max(median(q)*1e-4,realmin));
  score(cols)=mean(bsxfun(@rdivide,P(band,cols),q(band)),1);
 end
end
function x=noise_cp_(n,p,kind)
 x=sqrt(p/2)*(randn(n,1)+1i*randn(n,1));
 if strcmp(kind,'colored_step_35'),x=filter([1 .65],1,x)/sqrt(1+.65^2);end
 if startsWith(kind,'step_')
  frac=str2double(kind(6:end))/100;x(floor(n*frac)+1:end)=x(floor(n*frac)+1:end)*sqrt(2);
 elseif strcmp(kind,'colored_step_35')
  x(floor(n*.35)+1:end)=x(floor(n*.35)+1:end)*sqrt(2);
 end
end
function P=psd_cp_(x,nfft,hop,w,fs,U)
 nc=floor((numel(x)-nfft)/hop)+1;P=zeros(nfft,nc);
 for k=1:nc,v=x((k-1)*hop+(1:nfft)).*w;P(:,k)=abs(fftshift(fft(v))).^2/(fs*U);end
end
function v=ofdm_cp_(n,snr,p)
 nf=64;cp=16;ns=ceil(n/(nf+cp));v=zeros(ns*(nf+cp),1);idx=mod([-24:-1 1:24],nf)+1;
 for j=1:ns
  q=((2*randi([0,1],numel(idx),1)-1)+1i*(2*randi([0,1],numel(idx),1)-1))/sqrt(2);
  b=zeros(nf,1);b(idx)=q;u=ifft(b);v((j-1)*(nf+cp)+(1:nf+cp))=[u(end-cp+1:end);u];
 end
 v=v(1:n);v=v*sqrt(p*10^(snr/10)/max(mean(abs(v).^2),eps));
end
