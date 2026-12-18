function build_figure11_panel_selection
here=fileparts(mfilename('fullpath'));stage=fileparts(fileparts(here));stem='F11_panel_selection';out=fullfile(stage,'figures',stem);
T=readtable(fullfile(out,'data','case_mass_bounds.csv'),'TextType','string');T=T(T.Domain=="common",:);
Q=readtable(fullfile(out,'data','contrast_intervals.csv'),'TextType','string');Q=sortrows(Q(Q.Domain=="common"&Q.Level=="A2",:),'BlockID');
P=readtable(fullfile(out,'data','panel_choices.csv'),'TextType','string');P=P(P.Domain=="common",:);
assert(height(T)==48&&height(Q)==8);W=180;H=196;[f,c]=figure_start(stem,W,H);B=[0 .447 .698];O=[.835 .369 0];gray=[.42 .46 .49];
figure_label(c,3,192,'a  Discrete N choices: necessary bounds and qualified common witnesses',10,'bold');
plot(c,[18 25],[183 183],'-o','Color',B,'MarkerSize',3);figure_label(c,28,183,'X3',8.5,'normal');
plot(c,[47 54],[183 183],'-o','Color',O,'MarkerSize',3);figure_label(c,57,183,'\Lambda',8.5,'normal');
figure_label(c,83,183,'Solid: U, dotted: L, diamond: min_N U',8.5,'normal');
lim=ceil(max(T.Upper_kg(isfinite(T.Upper_kg)))/100000)*100;
for j=1:8
 row=ceil(j/4);col=mod(j-1,4)+1;ax=axes(f,'Position',[.075+(col-1)*.235,.66-(row-1)*.26,.18,.18]);hold(ax,'on');
 for k=1:2
  ids=[1 4];cols={B,O};a=sortrows(T(T.BlockID==Q.BlockID(j)&T.Topology==ids(k),:),'Nseg');assert(height(a)==3);
  plot(ax,a.Nseg,a.Lower_kg/1000,':','Color',cols{k},'LineWidth',1);
  plot(ax,a.Nseg,a.Upper_kg/1000,'-o','Color',cols{k},'MarkerSize',3,'LineWidth',1,'MarkerFaceColor','w');
  [v,ii]=min(a.Upper_kg);if isfinite(v),plot(ax,a.Nseg(ii),v/1000,'d','Color',cols{k},'MarkerSize',5,'MarkerFaceColor',cols{k});end
 end
 xlim(ax,[min(a.Nseg)-.3,max(a.Nseg)+.3]);ylim(ax,[0 lim]);xticks(ax,a.Nseg);yticks(ax,0:100:lim);figure_style(ax);ax.YGrid='on';
 title(ax,Q.BlockID(j),'FontSize',9,'FontWeight','bold');
 if col==1,ylabel(ax,'Mass (t)','FontSize',8.5);end
 xlabel(ax,'Panel count, N','FontSize',8.5);
end
figure_label(c,3,65,'b  A2: interval after each topology selects N from the same finite set',10,'bold');
ax=axes(f,'Position',[.105 .105 .85 .20]);hold(ax,'on');
for j=1:8
 col=[0 .498 .4];if Q.Partition(j)=="evaluation",col=[.467 .333 .557];end
 plot(ax,[j j],100*[Q.DeltaLower(j) Q.DeltaUpper(j)],'-','Color',col,'LineWidth',1.3);
 plot(ax,j,100*Q.DeltaLower(j),'_','Color',col,'MarkerSize',7);plot(ax,j,100*Q.DeltaUpper(j),'_','Color',col,'MarkerSize',7);
end
yline(ax,-1,'--','Color',[.15 .15 .15]);xline(ax,4.5,':','Color',gray);
xlim(ax,[.5 8.5]);ylim(ax,[-200 200]);xticks(ax,1:8);xticklabels(ax,Q.BlockID);yticks(ax,[-200 -100 0 100 200]);
ylabel(ax,'Symmetric contrast (%)','FontSize',8.5);figure_style(ax);ax.YGrid='on';
figure_label(c,3,8,'Dashed: -1% criterion. A2 combines min_N L and min_N U. Diamonds mark the best qualified witnesses.',8,'normal',gray);
figure_finish(f,out,stem,[W H],'Fresh finite-N A2 intervals and qualified common upper witnesses; separate lower and upper minimizers.');
end
