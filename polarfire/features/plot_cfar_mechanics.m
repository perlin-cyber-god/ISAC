function plot_cfar_mechanics(power, freqAxis_Hz, cutIdx, Nguard, Nref, alpha, titleStr)
    Ncells = numel(power); win_ = Nguard+Nref;
    loLead=max(cutIdx-win_,1); hiLead=cutIdx-Nguard-1;
    loLag=cutIdx+Nguard+1; hiLag=min(cutIdx+win_,Ncells);
    leadIdx = max(loLead,1):min(hiLead,Ncells);
    lagIdx  = max(loLag,1):min(hiLag,Ncells);
    guardIdx = (cutIdx-Nguard):(cutIdx+Nguard);
    noiseEst = mean([power(leadIdx); power(lagIdx)]);
    thr = alpha*noiseEst;
    fkHz = freqAxis_Hz/1e3;
    plot(fkHz, 10*log10(power), 'Color',[0.6 0.6 0.6],'LineWidth',1); hold on;
    plot(fkHz(leadIdx), 10*log10(power(leadIdx)), 'b.', 'MarkerSize',10);
    plot(fkHz(lagIdx),  10*log10(power(lagIdx)),  'b.', 'MarkerSize',10);
    plot(fkHz(guardIdx),10*log10(power(guardIdx)),'y.', 'MarkerSize',10);
    plot(fkHz(cutIdx),  10*log10(power(cutIdx)),  'ko','MarkerFaceColor','k','MarkerSize',7);
    yline(10*log10(noiseEst), 'b--','local noise estimate');
    yline(10*log10(thr), 'r-', sprintf('threshold (%.1fx est.)',alpha),'LineWidth',1.5);
    verdict = 'not detected'; vColor=[0.3 0.3 0.3];
    if power(cutIdx) > thr, verdict='DETECTED'; vColor='g'; end
    text(fkHz(cutIdx), 10*log10(power(cutIdx))+4, verdict, 'Color',vColor,'FontWeight','bold','HorizontalAlignment','center');
    xlabel('Frequency (kHz)'); ylabel('Power (dB)'); title(titleStr,'FontSize',9);
    legend({'full spectrum this column','reference cells (\rightarrow noise est.)','','guard cells (excluded)','cell under test'}, ...
        'Location','northoutside','FontSize',7,'NumColumns',2); grid on; hold off;
end
