% ERROR_CONTROL_CODING_DEMO Deterministic educational binary coding examples.
% Run: run('communication_examples/error_control_coding_demo.m')
% Base MATLAB R2016b+; no Communications Toolbox calls.
% Bits transmitted left-to-right. CRC coefficients MSB-first, zero initial
% register, explicit zero augmentation, no reflection or final XOR.
% Hamming positions 1..7 left-to-right: [p1 p2 d1 p4 d2 d3 d4].
% Convolutional state [m1 m2]=[previous input, input before that], zero start.
% Outputs [u XOR m1 XOR m2, u XOR m2], serialized v0 then v1.
% Hard Viterbi: Hamming metrics, known zero start, full-frame traceback,
% optional known final state ID 2*m1+m2. Strict '<' keeps first visited tie.
% NOT a standardized CRC/modem, random BER simulation, or Turbo/LDPC/Polar decoder.

%% 1. Even/odd parity and deliberate undetected double inversion.
data=[1 1 0 1]; pe=mod(sum(data),2); po=1-pe;
evenWord=[data pe]; oddWord=[data po];
assert(isequal(evenWord,[1 1 0 1 1]));
assert(isequal(oddWord,[1 1 0 1 0]));
assert(mod(sum(evenWord),2)==0 && mod(sum(oddWord),2)==1);
oneFlip=evenWord; oneFlip(2)=1-oneFlip(2);
twoFlip=evenWord; twoFlip([1 2])=1-twoFlip([1 2]);
assert(isequal(oneFlip,[1 0 0 1 1]) && mod(sum(oneFlip),2)==1);
assert(isequal(twoFlip,[0 0 0 1 1]) && mod(sum(twoFlip),2)==0);
fprintf('Parity: 1101 -> even 11011; odd 11010. Two inversions can pass.\n');

%% 2. CRC generation, independent serial-register check, and verification.
message=[1 1 0 1]; generator=[1 0 1 1]; degree=numel(generator)-1;
augmented=[message zeros(1,degree)];
[remainder,divisionStates]=crcRemainder(augmented,generator);
assert(isequal(augmented,[1 1 0 1 0 0 0]));
assert(isequal(remainder,[0 0 1]));
assert(isequal(divisionStates,[0 1 1 0 0 0 0;0 0 1 1 1 0 0; ...
    0 0 0 1 0 1 0;0 0 0 0 0 0 1]));
assert(isequal(serialRemainder(augmented,generator),remainder));
codewordCRC=[message remainder];
assert(isequal(codewordCRC,[1 1 0 1 0 0 1]));
assert(all(crcRemainder(codewordCRC,generator)==0));
assert(all(serialRemainder(codewordCRC,generator)==0));
for m=0:15
    msg=double(dec2bin(m,4)-'0');
    dividend=[msg zeros(1,degree)]; r=crcRemainder(dividend,generator);
    assert(isequal(r,serialRemainder(dividend,generator)));
    assert(all(crcRemainder([msg r],generator)==0));
end
for position=1:7
    damaged=codewordCRC; damaged(position)=1-damaged(position);
    assert(any(crcRemainder(damaged,generator)~=0));
end
% Enumerate all nonzero burst patterns of span <=degree within seven bits.
burstChecks=0;
for burstLength=1:degree
    for first=1:(8-burstLength)
        for interior=0:2^max(burstLength-2,0)-1
            if burstLength==1
                burst=1;
            elseif burstLength==2
                burst=[1 1];
            else
                burst=[1 double(dec2bin(interior,burstLength-2)-'0') 1];
            end
            error=zeros(1,7); error(first:first+burstLength-1)=burst;
            assert(any(crcRemainder(mod(codewordCRC+error,2),generator)~=0));
            burstChecks=burstChecks+1;
        end
    end
end
assert(burstChecks==23);
undetectedError=[0 0 0 1 0 1 1];
undetectedWord=mod(codewordCRC+undetectedError,2);
assert(isequal(undetectedWord,[1 1 0 0 0 1 0]));
assert(all(crcRemainder(undetectedWord,generator)==0));
fprintf('CRC: 1101000 / 1011 -> 001; transmitted 1101001 verifies to zero.\n');
fprintf('CRC checked 7 single flips and %d short bursts; nonzero generator multiple passes.\n',burstChecks);

%% 3. Hamming (7,4): matrix, required example, exhaustive single errors.
H=[1 0 1 0 1 0 1;0 1 1 0 0 1 1;0 0 0 1 1 1 1];
G=[1 1 1 0 0 0 0;1 0 0 1 1 0 0;0 1 0 1 0 1 0;1 1 0 1 0 0 1];
assert(all(all(mod(H*G.',2)==0)));
information=[1 0 1 1]; codewordH=hammingEncode(information);
assert(isequal(codewordH,[0 1 1 0 0 1 1]));
assert(isequal(codewordH,mod(information*G,2)));
received=codewordH; received(6)=1-received(6);
assert(isequal(received,[0 1 1 0 0 0 1]));
[corrected,syndrome,position]=hammingCorrect(received,H);
assert(isequal(syndrome,[0;1;1]) && position==6);
assert(isequal(corrected,[0 1 1 0 0 1 1]));
assert(isequal(corrected([3 5 6 7]),information));
words=zeros(16,7); singleChecks=0; doubleChecks=0;
for m=0:15
    info=double(dec2bin(m,4)-'0'); c=hammingEncode(info); words(m+1,:)=c;
    assert(all(mod(H*c.',2)==0));
    [clean,~,pos]=hammingCorrect(c,H);
    assert(pos==0 && isequal(clean,c));
    for j=1:7
        damaged=c; damaged(j)=1-damaged(j);
        [fixed,~,pos]=hammingCorrect(damaged,H);
        assert(pos==j && isequal(fixed,c));
        singleChecks=singleChecks+1;
    end
    % Extended parity: every double flip has nonzero seven-bit syndrome
    % and even overall check, so the SECDED table reports double error.
    extended=[c mod(sum(c),2)];
    for i=1:7
        for j=i+1:8
            damaged=extended; damaged([i j])=1-damaged([i j]);
            syn=mod(H*damaged(1:7).',2);
            assert(any(syn~=0) && mod(sum(damaged),2)==0);
            doubleChecks=doubleChecks+1;
        end
    end
end
assert(singleChecks==112 && doubleChecks==448);
extendedWords=[words mod(sum(words,2),2)];
assert(minimumDistance(words)==3 && minimumDistance(extendedWords)==4);
% Demonstrate failure outside single-error correction assumptions.
doubleDamaged=codewordH; doubleDamaged([1 2])=1-doubleDamaged([1 2]);
[wrong,~,pos]=hammingCorrect(doubleDamaged,H);
assert(pos==3 && ~isequal(wrong,codewordH) && all(mod(H*wrong.',2)==0));
fprintf('Hamming: 1011 -> 0110011; received 0110001 has syndrome (s4s2s1)=110.\n');
fprintf('Corrected position 6; checked %d single errors and %d extended-code double detections.\n', ...
    singleChecks,doubleChecks);

%% 4. Feedforward convolutional encoder: 111 and 101, explicit state order.
inputBits=[1 0 1 1];
[encoded,finalState]=convolutionalEncode(inputBits);
assert(isequal(encoded,[1 1 1 0 0 0 0 1]));
assert(isequal(finalState,[1 1]));
terminated=[inputBits 0 0];
[encodedTerminated,finalState]=convolutionalEncode(terminated);
assert(isequal(encodedTerminated,[1 1 1 0 0 0 0 1 0 1 1 1]));
assert(isequal(finalState,[0 0]));
receivedConv=encodedTerminated; receivedConv(1)=1-receivedConv(1);
[decoded,pathMetric,history]=viterbiHard(receivedConv,0);
assert(isequal(decoded,terminated) && pathMetric==1);
assert(isequal(decoded(1:end-2),inputBits));
expectedHistory=[0 1 2 2 3 4 1; inf inf 1 3 3 1 4; ...
    inf 1 2 1 3 4 3; inf inf 3 3 1 3 4];
assert(isequal(history,expectedHistory));
convChecks=0;
for m=0:15
    payload=double(dec2bin(m,4)-'0'); frame=[payload 0 0];
    encodedFrame=convolutionalEncode(frame);
    [decodedFrame,metric]=viterbiHard(encodedFrame,0);
    assert(isequal(decodedFrame,frame) && metric==0);
    for j=1:numel(encodedFrame)
        damaged=encodedFrame; damaged(j)=1-damaged(j);
        [decodedFrame,metric]=viterbiHard(damaged,0);
        assert(isequal(decodedFrame,frame) && metric==1);
        convChecks=convChecks+1;
    end
end
assert(convChecks==192);
[decodedUnterminated,metric]=viterbiHard(encoded,[]);
assert(isequal(decodedUnterminated,inputBits) && metric==0);
fprintf('Convolutional: 1011 -> 11100001; zero-tail frame -> 111000010111.\n');
fprintf('Hard Viterbi recovered 101100 with metric 1; %d single-flip frame cases checked.\n',convChecks);
figure('Name','Hard Viterbi path metrics: required terminated example');
plotHistory=history; plotHistory(~isfinite(plotHistory))=NaN;
plot(0:numel(terminated),plotHistory.','o-','LineWidth',1.1); grid on;
xlabel('Number of received pairs processed'); ylabel('Cumulative Hamming metric');
legend('State 00','State 01','State 10','State 11','Location','best');
title('Known start 00; final traceback constrained to 00; first coded bit flipped');

%% 5. Small algebra checks connect later concepts, not full iterative decoders.
Llr=4*1*0.2/0.5; posteriorZero=1/(1+exp(-Llr));
assert(abs(Llr-1.6)<1e-12 && abs(posteriorZero-0.832018385)<1e-9);
Htoy=[1 1 0 1 0 0;0 1 1 0 1 0;1 0 1 0 0 1];
assert(all(mod(Htoy*[1 0 1 1 1 0].',2)==0));
F=[1 0;1 1]; F4=kron(F,F);
assert(isequal(mod([0 0 1 1]*F4,2),[0 1 0 1]));
fprintf('All deterministic MATLAB assertions pass only if execution reaches this line.\n');
fprintf('No random-channel BER, soft Viterbi, Turbo/LDPC/Polar decoding or hardware tests.\n');

function [remainder,states]=crcRemainder(dividend,g)
    assert(g(1)==1 && g(end)==1 && numel(g)>=2);
    assert(all(dividend==0 | dividend==1) && all(g==0 | g==1));
    r=numel(g)-1; assert(numel(dividend)>=numel(g));
    work=double(dividend(:).'); states=zeros(0,numel(work));
    for i=1:numel(work)-r
        if work(i)==1
            work(i:i+r)=mod(work(i:i+r)+g,2);
            states(end+1,:)=work; %#ok<AGROW> Educational division trace.
        end
    end
    remainder=work(end-r+1:end);
end

function remainder=serialRemainder(dividend,g)
    r=numel(g)-1; remainder=zeros(1,r);
    for bit=dividend
        oldTop=remainder(1);
        remainder=[remainder(2:end) bit];
        remainder=mod(remainder+oldTop*g(2:end),2);
    end
end

function c=hammingEncode(info)
    assert(numel(info)==4 && all(info==0 | info==1));
    c=zeros(1,7); c([3 5 6 7])=info;
    c(1)=mod(sum(c([3 5 7])),2);
    c(2)=mod(sum(c([3 6 7])),2);
    c(4)=mod(sum(c([5 6 7])),2);
end

function [corrected,syndrome,position]=hammingCorrect(received,H)
    syndrome=mod(H*received(:),2);
    position=[1 2 4]*syndrome;
    corrected=received;
    if position~=0, corrected(position)=1-corrected(position); end
end

function d=minimumDistance(words)
    d=inf;
    for i=1:size(words,1)-1
        for j=i+1:size(words,1)
            d=min(d,sum(words(i,:)~=words(j,:)));
        end
    end
end

function [output,state]=convolutionalEncode(bits)
    state=[0 0]; output=zeros(1,2*numel(bits));
    for t=1:numel(bits)
        u=bits(t);
        output(2*t-1:2*t)=[mod(u+state(1)+state(2),2) mod(u+state(2),2)];
        state=[u state(1)];
    end
end

function [decoded,finalMetric,history]=viterbiHard(received,finalState)
    assert(mod(numel(received),2)==0 && all(received==0 | received==1));
    pairs=reshape(received,2,[]).'; steps=size(pairs,1);
    metric=[0;inf;inf;inf]; history=zeros(4,steps+1); history(:,1)=metric;
    predecessor=-ones(4,steps); survivorBit=zeros(4,steps);
    for t=1:steps
        nextMetric=inf(4,1);
        for state=0:3
            if ~isfinite(metric(state+1)), continue; end
            m1=floor(state/2); m2=mod(state,2);
            for u=0:1
                expected=[mod(u+m1+m2,2) mod(u+m2,2)];
                next=2*u+m1;
                candidate=metric(state+1)+sum(pairs(t,:)~=expected);
                if candidate<nextMetric(next+1)
                    nextMetric(next+1)=candidate;
                    predecessor(next+1,t)=state; survivorBit(next+1,t)=u;
                end
            end
        end
        metric=nextMetric; history(:,t+1)=metric;
    end
    if isempty(finalState)
        [finalMetric,best]=min(metric); state=best-1;
    else
        assert(isscalar(finalState) && finalState>=0 && finalState<=3);
        state=finalState; finalMetric=metric(state+1);
    end
    assert(isfinite(finalMetric),'Requested final state is unreachable.');
    decoded=zeros(1,steps);
    for t=steps:-1:1
        decoded(t)=survivorBit(state+1,t);
        state=predecessor(state+1,t);
    end
    assert(state==0,'Traceback did not reach declared zero initial state.');
end
