function build_figure10_mass_intervals
here=fileparts(mfilename('fullpath'));stage=fileparts(fileparts(here));stem='F10_common_mass_intervals';out=fullfile(stage,'figures',stem);
T=readtable(fullfile(out,'data','contrast_intervals.csv'),'TextType','string');
T=sortrows(T(T.Level=="A1"&T.Domain=="common",:),'Key');assert(height(T)==24);
W=180;H=200;[f,c]=figure_start(stem,W,H);B=[0 .447 .698];O=[.835 .369 0];gray=[.42 .46 .49];
figure_label(c,3,196,'a  Mass intervals for common designs',10,'bold');
figure_label(c,105,196,'b  Bounds on symmetric contrast',10,'bold');
plot(c,[27 34],[187 187],'-o','Color',B,'MarkerSize',3,'LineWidth',1);figure_label(c,36,187,'X3',8.5,'normal');
plot(c,[53 60],[187 187],'-o','Color',O,'MarkerSize',3,'LineWidth',1);figure_label(c,62,187,'\Lambda',8.5,'normal');
figure_label(c,105,187,'Criterion: \Delta \leq -1%',8.5,'normal');
ax=axes(f,'Position',[.125 .12 .405 .79]);hold(ax,'on');
upper=[T.U_X3_kg;T.U_Lambda_kg]/1000;finite=upper(isfinite(upper));lim=ceil(max(finite)/100)*100;
for j=1:24
 if mod(floor((j-1)/3),2)==0,patch(ax,[0 lim lim 0],[j-.5 j-.5 j+.5 j+.5],[.96 .97 .975],'EdgeColor','none');end
 for k=1:2
  lo=[T.L_X3_kg(j) T.L_Lambda_kg(j)]/1000;hi=[T.U_X3_kg(j) T.U_Lambda_kg(j)]/1000;cols={B,O};yy=j+(k-1.5)*.23;
  endpoint=hi(k);if ~isfinite(endpoint),endpoint=lim;end
  plot(ax,[lo(k) endpoint],[yy yy],'-','Color',cols{k},'LineWidth',1);
  plot(ax,lo(k),yy,'|','Color',cols{k},'MarkerSize',5,'LineWidth',1);
  if isfinite(hi(k)),plot(ax,hi(k),yy,'o','Color',cols{k},'MarkerFaceColor','w','MarkerSize',3);else,plot(ax,lim,yy,'>','Color',cols{k},'MarkerSize',4);end
 end
end
set(ax,'YDir','reverse','YTick',1:24,'YTickLabel',replace(T.Key,'_N',' / '));ylim(ax,[.5 24.5]);xlim(ax,[0 lim]);
yline(ax,12.5,'--','Color',gray);xlabel(ax,'Mass (t): necessary L to qualified U','FontSize',8.5);figure_style(ax);ax.XGrid='on';

ax=axes(f,'Position',[.635 .12 .325 .79]);hold(ax,'on');
limits=100*[min(T.DeltaLower),max(T.DeltaUpper)];span=[floor(limits(1)/20)*20 ceil(limits(2)/20)*20];
if ~all(isfinite(span)),span=[-200 200];end
for j=1:24
 if mod(floor((j-1)/3),2)==0,patch(ax,[span(1) span(2) span(2) span(1)],[j-.5 j-.5 j+.5 j+.5],[.96 .97 .975],'EdgeColor','none');end
 col=gray;if T.Decision(j)=="supported",col=[0 .498 .4];elseif T.Decision(j)=="refuted",col=[.467 .333 .557];end
 plot(ax,100*[T.DeltaLower(j) T.DeltaUpper(j)],[j j],'-|','Color',col,'LineWidth',.95,'MarkerSize',5);
end
xline(ax,-1,'--','Color',[.1 .1 .1],'LineWidth',1);yline(ax,12.5,'--','Color',gray);
set(ax,'YDir','reverse','YTick',1:24,'YTickLabel',{});ylim(ax,[.5 24.5]);xlim(ax,span);xlabel(ax,'Symmetric mass contrast (%)','FontSize',8.5);figure_style(ax);ax.XGrid='on';
figure_label(c,3,13,sprintf('Development: %d supported, %d refuted and %d unresolved. Evaluation: %d, %d and %d.',...
 sum(T.Decision(1:12)=="supported"),sum(T.Decision(1:12)=="refuted"),sum(T.Decision(1:12)=="unresolved"),...
 sum(T.Decision(13:24)=="supported"),sum(T.Decision(13:24)=="refuted"),sum(T.Decision(13:24)=="unresolved")),8,'normal');
figure_label(c,3,6,'Rows: block / fixed N. Dashed horizontal line separates development and evaluation (four outer blocks each).',8,'normal',gray);
figure_finish(f,out,stem,[W H],'Fresh formal A1 common-design intervals; model-conditional bounds, not globally optimized masses or physical calibration.');
end
