function build_figure13_decision_geometry
stage=fileparts(fileparts(fileparts(mfilename('fullpath'))));T=readtable(fullfile(stage,'figures','F13_mass_decision_geometry','data','decision_geometry.csv'),'TextType','string');T.LowerOnlyClosureCompatible=strcmpi(string(T.LowerOnlyClosureCompatible),'true');A=T(T.Level=="A1",:);C=T(T.Level=="A2",:);q=1.99/2.01;
W=180;H=132;B=[0 .447 .698];O=[.835 .369 0];G=[0 .498 .4];P=[.46 .32 .60];ink=[.09 .14 .18];
f=figure('Visible','off','Color','w','Units','centimeters','Position',[2 2 W/10 H/10],'PaperUnits','centimeters','PaperPosition',[0 0 W/10 H/10],'PaperSize',[W/10 H/10],'Renderer','painters');set(f,'DefaultAxesFontName','Times New Roman','DefaultAxesFontSize',8.5,'DefaultTextFontName','Times New Roman','DefaultTextFontSize',8.5);
c=axes(f,'Position',[0 0 1 1],'XLim',[0 W],'YLim',[0 H],'Visible','off');hold(c,'on');label(3,128,'a  Geometry of the mass ordering decision');label(100,128,'b  Required change to the X3 upper bound');
ax=axes(f,'Position',[.10 .39 .40 .51]);hold(ax,'on');patch(ax,[0 1 1],[0 q 0],[.91 .97 .94],'EdgeColor','none');plot(ax,[0 1],[0 q],'-','Color',G,'LineWidth',1);yline(ax,q,':','Color',[.5 .5 .5]);
p1=plot(ax,A.LowerLambdaOverUpperLambda,A.UpperX3OverUpperLambda,'o','Color',B,'MarkerFaceColor','w','MarkerSize',4);p2=plot(ax,C.LowerLambdaOverUpperLambda,C.UpperX3OverUpperLambda,'d','Color',P,'MarkerFaceColor',P,'MarkerSize',5);legend(ax,[p1 p2],{'A1 matched N','A2 panel selection'},'Location','northeast','Box','off','FontSize',8);
xlim(ax,[0 1]);ylim(ax,[0 max(1.5,1.08*max(T.UpperX3OverUpperLambda))]);xlabel(ax,'L_{\Lambda} / U_{\Lambda}');ylabel(ax,'U_{X3} / U_{\Lambda}');text(ax,.51,.27,'\Delta_U \leq -1%','Color',G,'FontSize',9);style(ax);
ax=axes(f,'Position',[.64 .39 .31 .51]);hold(ax,'on');for j=1:height(C),col=G;if startsWith(C.BlockID(j),"V"),col=P;end;barh(ax,j,C.RequiredUpperReductionPercent(j),.6,'FaceColor',col,'EdgeColor','none');text(ax,C.RequiredUpperReductionPercent(j)+1,j,sprintf('%.1f%%',C.RequiredUpperReductionPercent(j)),'FontSize',8);end
yticks(ax,1:8);yticklabels(ax,C.BlockID);ax.YDir='reverse';xlim(ax,[0 100]);xlabel(ax,'Required reduction in upper bound (%)');style(ax);
label(3,34,'c  Two complementary routes to the same threshold');
text(c,5,25,'Improve the X3 feasible witness','FontSize',9,'FontWeight','bold','Color',B);text(c,5,18,'U_{X3} \leq q L_{\Lambda}','FontSize',9);text(c,5,11,'Recompute qualification for the new section vector.','FontSize',8,'Color',ink);
text(c,98,25,'Strengthen the Lambda necessary bound','FontSize',9,'FontWeight','bold','Color',G);text(c,98,18,'L_{\Lambda} \geq U_{X3} / q','FontSize',9);text(c,98,11,sprintf('Compatible with current witnesses: %d/24 A1 and %d/8 A2.',sum(A.LowerOnlyClosureCompatible),sum(C.LowerOnlyClosureCompatible)),'FontSize',8,'Color',ink);
text(c,3,3.5,'q = 1.99 / 2.01. Horizontal line: certificate ceiling when only L_{\Lambda} increases.','FontSize',8,'Color',[.4 .4 .4]);
study_export_figure(f,stage,'F13_mass_decision_geometry','F13_mass_decision_geometry',[W H],'Derived algebraic decision geometry of frozen common-design bounds; no additional optimization or independent sample.');
 function label(x,y,s),text(c,x,y,s,'FontSize',10,'FontWeight','bold','Color',ink);end
end
function style(ax),ax.Box='off';ax.TickDir='out';ax.LineWidth=.65;ax.YGrid='on';ax.GridAlpha=.15;ax.Layer='top';end
