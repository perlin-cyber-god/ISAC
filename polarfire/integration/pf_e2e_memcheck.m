function status = pf_e2e_memcheck(minAvailableGiB, stage)
% Linux-only proactive RAM+swap status. Does not allocate large arrays.
if nargin<1 || isempty(minAvailableGiB), minAvailableGiB=4; end
if nargin<2, stage='unspecified'; end
status=struct('availableGiB',NaN,'swapFreeGiB',NaN,'vmRssGiB',NaN);
if ~isunix || ismac,return;end
[fid,msg]=fopen('/proc/meminfo','r');
if fid<0, warning('Could not inspect /proc/meminfo: %s',msg);return;end
raw=fread(fid,'*char')';fclose(fid);
status.availableGiB=field_gib(raw,'MemAvailable');
status.swapFreeGiB=field_gib(raw,'SwapFree');
[fid,~]=fopen('/proc/self/status','r');
if fid>=0
    rawStatus=fread(fid,'*char')';fclose(fid);
    status.vmRssGiB=field_gib(rawStatus,'VmRSS');
end
fprintf('[MEM] %-28s available %.2f GiB, swap free %.2f GiB, MATLAB RSS %.2f GiB\n', ...
    stage,status.availableGiB,status.swapFreeGiB,status.vmRssGiB);
if minAvailableGiB>0 && isfinite(status.availableGiB) && status.availableGiB<minAvailableGiB
    error('PolarFire:LowMemory', ['Only %.2f GiB memory available (minimum %.2f GiB). ' ...
        'Stopping to protect desktop. Close memory-heavy apps, save work, start a fresh MATLAB session.'], ...
        status.availableGiB,minAvailableGiB);
end
end
function val=field_gib(txt,key)
% Anchored search prevents MemFree incorrectly matching SwapFree etc.
tok=regexp(txt,['(?m)^',key,'\s*:\s*(\d+)\s*kB'], 'tokens','once');
if isempty(tok),val=NaN;else,val=str2double(tok{1})/(1024^2);end
end
