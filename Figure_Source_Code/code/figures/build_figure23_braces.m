function build_figure23_braces
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
stem='F23_brace_order';fld=fullfile(root,'figures',stem,'data');
T=readtable(fullfile(fld,'transition_ratios.csv'),'TextType','string');
C=readtable(fullfile(fld,'transition_counts.csv'),'TextType','string');
U=readtable(fullfile(fld,'brace_masses.csv'),'TextType','string');
assert(height(T)==152 && height(C)==8 && height(U)==72);
C=sortrows(C,'Block');T=sortrows(T,{'Block','Count'});
W=180;H=121;
[f,c]=figure_start(stem,W,H);
set(f,'DefaultAxesFontSize',9.1,'DefaultTextFontSize',9.1);
set(c,'Tag','GeometricBraceMass','Clipping','off','FontSize',9.1);
ink=[23 36 46]/255;teal=[0 127 102]/255;violet=[119 85 142]/255;
slate=[101 114 123]/255;orange=[213 94 0]/255;blue=[0 114 178]/255;
rule=[201 212 220]/255;lite=[239 244 247]/255;grey=[167 183 194]/255;
white=[1 1 1];
lab(1,117.5,'(a)',11.5,ink,'left',true);
curve([13 18],117.5*[1 1],teal,1.34,'-');lab(19.7,117.5,'D01',9.1,ink,'left',false);
curve([31.4 36.4],117.5*[1 1],violet,1.34,'--');lab(38,117.5,'D04',9.1,ink,'left',false);
curve([50.8 55.8],117.5*[1 1],grey,.95,'-');lab(57.7,117.5,'Other blocks',9.1,ink,'left',false);
xx=@(n)15.2+(n-2)*68/18;
yy=@(v)70.9+(v-.2)*41/1.6;
assert(min(T.ContinuousRatio)>=.2 && max(T.ContinuousRatio)<=1.8);
for t=.2:.4:1.81
 col=rule;ls='-';lw=.42;
 if abs(t-1)<1e-6,col=slate;ls='--';lw=.78;end
 curve(xx([2 20]),yy([t t]),col,lw,ls);
 lab(13.6,yy(t),sprintf('%.1f',t),8.9,ink,'right',false);
end
for n=2:3:20
 curve(xx(n)*[1 1],[69.7 70.9],ink,.65,'-');
 lab(xx(n),67.2,num2str(n),9,ink,'center',false);
end
curve(xx([2 2 20]),yy([1.8 .2 .2]),ink,.72,'-');
ylabelat(3.0,91.4,'Brace mass ratio');
texlab(49.2,62.6,'Panel count {\itN}',9.3,ink,'center');
for i=[2 3 5 6 7 8 1 4]
 z=T(T.Block==C.Block(i),:);ns=z.Count;ys=z.ContinuousRatio;
 assert(isequal(ns',(2:20)));
 col=grey;ls='-';lw=.70;
 if i==1,col=teal;lw=1.38;elseif i==4,col=violet;lw=1.31;ls='--';end
 curve(xx(ns),yy(ys),col,lw,ls);
 if i==1||i==4,point(xx(C.CountLow(i)),yy(1),'o',4.8,col,white,1.17);end
end
lab(90.2,117.5,'(b)',11.5,ink,'left',true);
point(104.3,117.5,'o',4.7,blue,blue,.52);lab(107.1,117.5,'X3',9.25,ink,'left',false);
point(118.4,117.5,'^',5.1,orange,orange,.55);lab(121.2,117.5,char(923),9.6,ink,'left',false);
point(132.7,117.5,'o',8.65,violet,'none',1.0);
point(132.7,117.5,'^',4.8,orange,orange,.55);
lab(135.6,117.5,'Order changes',9.1,ink,'left',false);
lab(171.5,117.5,'Equality',9.1,ink,'center',true);
gridx=@(n)102.2+3.31*(n-2);
flips=0;
for i=1:8
 yc=109.5-5.15*(i-1);z=T(T.Block==C.Block(i),:);
 if mod(i,2)==0,box(90.2,yc-2.55,89.3,5.1,lite);end
 lab(99.5,yc,char(C.Block(i)),9.0,ink,'right',false);
 for n=2:20
  x=gridx(n);b=z.DiscreteRatio(n-1)<1;u=z.ContinuousRatio(n-1)<1;
  if b~=u
   point(x,yc,'o',8.35,violet,'none',.96);flips=flips+1;
  end
  if b
   point(x,yc,'o',4.1,blue,blue,.51);
  else
   point(x,yc,'^',4.65,orange,orange,.5);
  end
 end
 lab(171.6,yc,sprintf('%.4f',C.CountLow(i)),8.85,ink,'center',false);
end
assert(flips==4)
curve([164.45 164.45],[70.9 112.1],rule,.55,'-');
curve([90.2 179.5],[112.1 112.1],rule,.55,'-');
curve([90.2 179.5],[70.9 70.9],rule,.55,'-');
for n=2:2:20,lab(gridx(n),67.2,num2str(n),8.9,ink,'center',false);end
texlab(132,62.6,'Panel count {\itN}',9.3,ink,'center');
curve([.7 179.5],59.45*[1 1],rule,.62,'-');
lab(1,55.5,'(c)',11.5,ink,'left',true);
point(18.1,55.5,'s',5.2,slate,white,.93);lab(21,55.5,'Catalogue minimum',9.15,ink,'left',false);
point(64.0,55.5,'o',5.15,blue,blue,.52);
lab(67.1,55.5,'Lighter X3 braces',9.15,ink,'left',false);
point(103,55.5,'^',5.65,orange,orange,.54);
lab(106.3,55.5,['Lighter ' char(923) ' braces'],9.15,ink,'left',false);
curve([143 149],55.5*[1 1],slate,.8,'--');lab(151.1,55.5,'Equal mass',9.15,ink,'left',false);
a=15.2;bw=20.38;bot=12.85;top=50.75;
py=@(v)bot+(v-.4)*(top-bot);
for i=2:2:8,box(a+(i-1)*bw,1,bw,top-1,lite);end
for v=.4:.2:1.41
 ls='-';lw=.42;col=rule;if abs(v-1)<1e-6,ls='--';lw=.78;col=slate;end
 curve([a a+8*bw],py([v v]),col,lw,ls);lab(13.6,py(v),sprintf('%.1f',v),8.85,ink,'right',false);
end
ylabelat(3,31.75,'Brace mass ratio');
texlab(11.3,8.98,'{\itN}',9.6,ink,'center');
selected=0;favour=0;
for i=1:8
 z=T(T.Block==C.Block(i)&T.Selected==1,:);
 assert(height(z)==3);centre=a+(i-.5)*bw;
 lab(centre,3.05,char(C.Block(i)),9.1,ink,'center',true);
 for j=1:3
  x=centre+(j-2)*bw/3;lab(x,8.92,num2str(z.Count(j)),9.0,ink,'center',false);
  q=U(U.Pair==z.Pair(j)&U.Sections=="commonRoleSmall",:);assert(height(q)==1)
  start=z.DiscreteRatio(j);finish=q.BraceMassRatio;
  assert(min(start,finish)>.4&&max(start,finish)<1.4)
  if finish<1,col=blue;glyph='o';sz=5.2;favour=favour+1;else,col=orange;glyph='^';sz=5.7;end
  curve([x-.94 x+.94],py([start finish]),slate,.83,'-');
  point(x-.94,py(start),'s',4.85,slate,white,.88);
  point(x+.94,py(finish),glyph,sz,col,col,.53);selected=selected+1;
 end
end
assert(selected==24&&favour==14);
curve([a a a+8*bw],[top bot bot],ink,.72,'-');
setappdata(f,'PanelDesignComplete',true);set(f,'FileName','');
study_export_figure(f,root,stem,stem,[W H],'Grouped brace masses, 8 geometries and 19 integer panel counts.');
 function lab(x,y,str,fs,col,hor,bold)
  wt='normal';if bold,wt='bold';end
  text(c,x,y,str,'Color',col,'FontName','Times New Roman','FontWeight',wt,'FontSize',fs,...
   'Interpreter','none','HorizontalAlignment',hor,'VerticalAlignment','middle','Clipping','off');
 end
 function texlab(x,y,str,fs,col,hor)
  text(c,x,y,str,'Color',col,'FontName','Times New Roman','FontSize',fs,'Interpreter','tex',...
   'HorizontalAlignment',hor,'VerticalAlignment','middle','Clipping','off');
 end
 function ylabelat(x,y,str)
  text(c,x,y,str,'Color',ink,'FontName','Times New Roman','FontSize',9.3,'Interpreter','none',...
   'HorizontalAlignment','center','VerticalAlignment','middle','Rotation',90,'Clipping','off');
 end
 function curve(x,y,col,lw,ls)
  line(c,x,y,'Color',col,'LineWidth',lw,'LineStyle',ls);
 end
 function box(x,y,sx,sy,col)
  patch(c,'XData',x+[0 sx sx 0],'YData',y+[0 0 sy sy],'FaceColor',col,'EdgeColor','none');
 end
 function point(x,y,style,sz,color,fill,lw)
  line(c,x,y,'LineStyle','none','Marker',style,'MarkerSize',sz,'MarkerEdgeColor',color,...
   'MarkerFaceColor',fill,'LineWidth',lw);
 end
end
