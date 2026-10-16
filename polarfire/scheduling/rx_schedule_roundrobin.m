function [tunedCh, isDead] = rx_schedule_roundrobin(tQuery, rxDwell, retuneDead, nCh, phaseOffset)
    slotTime = rxDwell+retuneDead;
    tLocal = mod(tQuery - phaseOffset, slotTime*nCh);
    slotIdx = floor(tLocal/slotTime);
    withinSlot = mod(tLocal, slotTime);
    tunedCh = mod(slotIdx, nCh)+1;
    isDead = withinSlot > rxDwell;
end
