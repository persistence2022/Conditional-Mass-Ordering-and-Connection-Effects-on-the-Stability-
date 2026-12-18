function build_figure14_directional_partition
stage=fileparts(fileparts(fileparts(mfilename('fullpath'))));data=fullfile(stage,'figures','F14_directional_partition','data');T=readtable(fullfile(data,'n4_conditions.csv'),'TextType','string');Q=readtable(fullfile(data,'selected_positive_trials.csv'),'TextType','string');Q.Pass=logical(Q.Pass);
W=180;H=156;B=[0 .447 .698];G=[0 .498 .4];gray=[.64 .67 .69];ink=[.09 .14 .18];light=[.94 .95 .96];
f=figure('Visible','off','Color','w','Units','centimeters','Position',[2 2 W/10 H/10],'PaperUnits','centimeters','PaperPosition',[0 0 W/10 H/10],'PaperSize',[W/10 H/10],'Renderer','painters');set(f,'DefaultAxesFontName','Times New Roman','DefaultAxesFontSize',8.5,'DefaultTextFontName','Times New Roman','DefaultTextFontSize',8.5);
c=axes(f,'Position',[0 0 1 1],'XLim',[0 W],'YLim',[0 H],'Visible','off');hold(c,'on');label(3,152,'a  Which partition resolves positive energy?');label(101,152,'b  Angular subdivision at \alpha = 3.0274');label(3,68,'c  Work at the largest tested multiplier');label(101,68,'d  Executed qualification cost');
ax=axes(f,'Position',[.16 .60 .34 .32]);hold(ax,'on');betas=[1.0001 1.02 1.1 1.25 1.5];names={'X3 original','X3 2500','X3 25000','\Lambda original','\Lambda 2500','\Lambda 25000'};
for row=1:6
 tp=1;if row>3,tp=4;end;k=[0 2500 25000];k=k(mod(row-1,3)+1);
 for col=1:5
  a=T(T.Topology==tp & T.K2_kNm_rad==k & abs(T.Beta-betas(col))<1e-8,:);color=light;value='';
  if ~isempty(a),color=gray;if a.Method=="row partition",color=G;elseif a.Method=="angle partition",color=B;end;value=num2str(a.Trials);end
  patch(ax,col+[-.46 .46 .46 -.46],row+[-.43 -.43 .43 .43],color,'EdgeColor','w','LineWidth',.5);
  text(ax,col,row,value,'HorizontalAlignment','center','FontSize',8,'Color','w');
 end
end
xlim(ax,[.5 5.5]);ylim(ax,[.5 6.5]);ax.YDir='reverse';xticks(ax,1:5);xticklabels(ax,{'1.0001','1.02','1.10','1.25','1.50'});yticks(ax,1:6);yticklabels(ax,names);xlabel(ax,'Test factor / full circle box factor');ax.TickLength=[0 0];ax.Box='off';
text(c,5,82,'Row partition','Color',G,'FontSize',8.5,'FontWeight','bold');text(c,35,82,'Angle partition','Color',B,'FontSize',8.5,'FontWeight','bold');text(c,67,82,'Unresolved','Color',gray,'FontSize',8.5,'FontWeight','bold');
text(c,5,76,'Cell values: operator trials. Pale cells were not tested.','FontSize',8,'Color',[.4 .4 .4]);
ax=axes(f,'Position',[.68 .60 .28 .32]);hold(ax,'on');lc=[1 2 3 4 6 7 8 9 10 11 12 14 15 16];labs={'01','02','03,05','04','06','07','08','09,13','10','11','12','14','15','16'};
for j=1:numel(lc)
 a=Q(Q.LoadCase_0All==lc(j)&Q.Pass,:);
 for z=1:height(a),color=G;if a.Level(z)>1,color=B;end;patch(ax,[a.Left_deg(z) a.Right_deg(z) a.Right_deg(z) a.Left_deg(z)],j+[-.42 -.42 .42 .42],color,'EdgeColor','w','LineWidth',.55);end
end
ax.YDir='reverse';xlim(ax,[0 360]);ylim(ax,[.5 14.5]);xticks(ax,0:90:360);yticks(ax,1:14);yticklabels(ax,labs);xlabel(ax,'Wind direction (deg)');ylabel(ax,'Source load row IDs');ax.Box='off';ax.TickLength=[0 0];
text(c,102,82,'X3 with k_2 = k_3 = 2500 kN m/rad','FontSize',8.2);text(c,102,76,'Six source rows require sectors of 90 degrees.','FontSize',8.2);
ax=axes(f,'Position',[.16 .16 .34 .23]);hold(ax,'on');counts=zeros(6,3);
for row=1:6,tp=1;if row>3,tp=4;end;k=[0 2500 25000];k=k(mod(row-1,3)+1);a=T(T.Topology==tp&T.K2_kNm_rad==k,:);[~,j]=max(a.Beta);R=readtable(fullfile(stage,a.TrialPath(j)));counts(row,:)=[sum(R.Level==0) sum(R.Level==1) sum(R.Level>1)];end
b=barh(ax,1:6,counts,.62,'stacked');b(1).FaceColor=[.25 .29 .33];b(2).FaceColor=G;b(3).FaceColor=B;for j=1:3,b(j).EdgeColor='none';end
ax.YDir='reverse';yticks(ax,1:6);yticklabels(ax,names);xlabel(ax,'Operator trials');style(ax);legend(ax,{'Global','Load row','Angle'},'Position',[.16 .393 .34 .025],'Orientation','horizontal','Box','off','FontSize',8);
ax=axes(f,'Position',[.68 .16 .28 .23]);hold(ax,'on');for j=1:height(T),col=gray;if T.Method(j)=="row partition",col=G;elseif T.Method(j)=="angle partition",col=B;end;mark='o';if T.Topology(j)==4,mark='^';end;plot(ax,T.Trials(j),T.Seconds(j),mark,'MarkerFaceColor',col,'MarkerEdgeColor',col,'MarkerSize',4);end
xlabel(ax,'Operator trials');ylabel(ax,'Wall time (s)');style(ax);
text(c,3,7,'n = 4 subsegments. X3 and \Lambda denote distinct fixed designs. All 16 recorded load rows are checked.','FontSize',8,'Color',[.4 .4 .4]);
study_export_figure(f,stage,'F14_directional_partition','F14_directional_partition',[W H],'Actual study exploratory direction qualifications; 26 unique n4 cases. Row versus angle partition is distinguished using executed trial levels; source-row duplicates share panels.');
 function label(x,y,s),text(c,x,y,s,'FontSize',10,'FontWeight','bold','Color',ink);end
end
function style(ax),ax.Box='off';ax.TickDir='out';ax.LineWidth=.65;ax.YGrid='on';ax.GridAlpha=.15;ax.Layer='top';end
