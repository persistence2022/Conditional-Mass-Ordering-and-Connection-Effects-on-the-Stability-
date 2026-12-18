from pathlib import Path
import json,csv,math
S=Path(__file__).resolve().parent
form=json.loads((S/'equations.json').read_text(encoding='utf8'))
ink='17242E'
ref='475E6C'
light='CCD8DF'
blue='0072B2'
orange='D55E00'
teal='007F66'
plum='77558E'
E=[]
def add(kind,name,**kw):
    assert name not in (a['name'] for a in E),name
    E.append(dict(kind=kind,name=name,**kw))
def txt(n,label,x,y,w,size=27,col=ink,b=False,align='center',g=''):
    add('text',n,text=label,x=x,y=y,w=w,h=math.ceil((label.count('\n')+1)*size*1.35),size=size,color=col,bold=b,align=align,group=g)
def eq(n,x,y,w,size=31,col=ink,g=''):
    txt(n,'MATH',x,y,w,size,col,g=g)
    E[-1].update(math=form[n],h=math.ceil(size*(2.95 if '<m:f>' in form[n] else 1.68)))
def line(n,x,y,X,Y,c=ink,W=2.45,end=False,dash=False,g=''):
    add('line',n,x=x,y=y,x2=X,y2=Y,color=c,width=W,arrow=end,dash=dash,group=g)
def poly(n,pts,col,W,g=''):
    add('polyline',n,points=pts,fill='none',stroke=col,width=W,group=g)
def shape(n,x,y,w,h,fill='none',stroke='none',W=1.5,g='',kind='rect'):
    add(kind,n,x=x,y=y,w=w,h=h,fill=fill,stroke=stroke,width=W,group=g)
def circ(n,cx,cy,r,fill='none',stroke=light,W=2,g=''):
    shape(n,cx-r,cy-r,2*r,2*r,fill,stroke,W,g,'ellipse')
def down(n,x,y,Y,c,dash=False):
    line(n,x,y,x,Y,c,3.05,True,dash)
def guide(n,x,y,w):
    line(n,x,y,x+w,y,light,1.7)
def band(k,title,y,xend):
    txt('panel_'+k,'('+k+')',28,y,53,37,ink,True,'left')
    txt('title_'+k,title,87,y+1,870,35,ink,True,'left')
    if xend:guide('rule_'+k,xend,y+24,1570-xend)
def load(name):
    with (S/'data'/name).open(encoding='utf-8-sig') as f:return list(csv.DictReader(f))
def rx(s,sty=''):
    return '<m:r>'+('<m:rPr><m:sty m:val="'+sty+'"/></m:rPr>' if sty else '')+'<m:t>'+s+'</m:t></m:r>'
def sub(c,s):
    return '<m:sSub><m:e>'+rx(c)+'</m:e><m:sub>'+s+'</m:sub></m:sSub>'
band('a','Shared structural inputs',10,496)
pairs=[('T1',139,blue,164),('T4',345,orange,100)]
edges={t:load('C005_'+t+'_edges_projected.csv') for t,*_ in pairs}
yr=[float(r['ProjectedY'+q+'_m']) for rows in edges.values() for r in rows for q in 'ij']
scale=189/(max(yr)-min(yr))
for t,cx,col,ne in pairs:
    assert len(edges[t])==ne
    feet={}
    def pt(r,q):
        return (cx+scale*float(r['ProjectedX'+q+'_m']),88+scale*(max(yr)-float(r['ProjectedY'+q+'_m'])))
    for r in edges[t]:
        line('member_'+t+'_'+r['ElementID'],*pt(r,'i'),*pt(r,'j'),col,2.12 if r['MemberClass']=='1' else 1.46,g='Structure_'+t)
        for q in 'ij':
            if float(r['Z'+q+'_m'])==0:feet[r['Node'+q.upper()]]=pt(r,q)
    assert len(feet)==4
    for nn,(X,Y) in feet.items():
        circ('foot_'+t+'_'+nn,X,Y,3.5,ink,ink,1,'Supports_'+t)
    line('gravity_'+t,cx,59,cx,82,ink,2.75,True)
    line('wind_'+t,cx+90,106,cx+29,106,ink,2.75,True)
    eq('topology_'+t,cx-40,282,80,31,col)
txt('geometry_example','C005 at a common scale',30,322,433,25,ref)
for i,x in enumerate([465,994]):line('input_division_'+str(i),x,73,x,343,light,1.6)
txt('data_heading','Geometry and section catalogue',480,70,498,31,ink,True)
eq('dimensions',480,112,498,31)
for i,(cx,r) in enumerate([(604,25),(729,36),(854,45)]):
    circ('section_outer'+str(i),cx,209,r,'E8F4FA',blue,2.4,'Tubular_sections')
    circ('section_inner'+str(i),cx,209,r*.78,'FFFFFF',blue,1.95,'Tubular_sections')
txt('catalogue','763 tubular sections',486,269,488,29,ink)
txt('groups','Common grouping rules and panel sets',468,315,523,25,ref)
txt('loads_heading','Loads and boundary conditions',1010,70,555,31,ink,True)
cx,cy=1128,204
circ('wind_circle',cx,cy,55,'F0F8F7',teal,1.8,'Wind_directions')
for j in range(8):
    a=math.pi*j/4
    line('wind_radial'+str(j),cx+91*math.cos(a),cy+91*math.sin(a),cx+59*math.cos(a),cy+59*math.sin(a),teal,2.65,True,False,'Wind_directions')
eq('direction',cx-30,cy-24,60,35,teal)
txt('row_count','16 load rows',1238,126,322,28,ink,False,'left')
txt('vector_count','14 distinct vectors',1238,166,322,28,ink,False,'left')
txt('kinematics','Rigid top coupling',1238,206,322,28,ink,False,'left')
txt('supports','Fixed bases',1238,246,322,28,ink,False,'left')
txt('elastic','Elastic beams and end springs',1020,312,388,26,ref,False,'left')
eq('spring_inputs',1397,306,148,30)
guide('shared_bus',30,364,1540)
band('b','Coupled analyses',377,0)
for j,(x,c) in enumerate([(446,blue),(800,teal),(1324,plum)]):
    down('feed_'+str(j),x,364,427,c)
for i,x in enumerate([539,1062]):line('analysis_division_'+str(i),x,438,x,1070,light,1.6)
for n,s,x,c in [('mass','Discrete mass bounds',28,blue),('direction','Continuous wind direction',551,teal),('joint','Connection mechanics',1076,plum)]:
    txt(n+'_heading',s,x,433,493,33,c,True)
    line(n+'_rule',x+12,485,x+482,485,c,2.2)
txt('lower_task','Catalogue\nrelaxation',35,506,176,28,ink,True)
txt('upper_task','Two starts\nEqual budgets',240,506,277,28,ink,True)
down('lower_bound_link',123,595,669,blue)
eq('lower_symbol',35,686,176,35,blue)
down('search_to_repair',379,595,623,blue)
shape('repair_area',252,632,253,94,'EFF7FC',blue,1.7)
txt('repair_task','Check responses\nRepair sections',252,641,253,26)
down('repair_to_qualification',379,730,766,blue)
txt('qualification','Qualify one design\nfor three restraints',243,772,271,27,ink,True)
line('repair_return_a',240,810,219,810,blue,2.7,False,True)
line('repair_return_b',219,810,219,679,blue,2.7,False,True)
line('repair_return_c',219,679,251,679,blue,2.7,True,False)
down('qualified_to_upper',379,850,871,blue)
eq('upper_symbol',280,877,198,35,blue)
line('lower_rail',123,750,123,943,blue,2.7)
line('upper_rail',379,925,379,943,blue,2.7)
line('enclosure_join',123,943,379,943,blue,2.7)
down('bound_to_interval',251,943,964,blue)
eq('mass_enclosure',29,966,491,32,blue)
txt('panel_decision','Matched and selected panel counts',29,1032,491,26,ref)
txt('force_task','Reconstruct end compression',556,506,486,28,ink,True)
force=load('force_envelopes.csv')
s=[float(r['EndI_N']) for r in force]
def fy(z):return 561+(max(s)-z)/(max(s)-min(s))*101
xc=623
line('force_abscissa',xc,fy(0),991,fy(0),ref,1.9,True,False,'Harmonic_force')
line('force_ordinate',xc,676,xc,546,ref,1.9,True,False,'Harmonic_force')
poly('harmonic_curve',[[xc+347*float(r['Angle_deg'])/360,fy(v)] for r,v in zip(force,s)],teal,4.0,'Harmonic_force')
eq('force_axis',570,540,47,29,teal)
eq('theta_axis',993,fy(0)-22,45,29,teal)
eq('harmonic_equation',553,683,493,29,teal)
down('harmonic_to_sector',800,730,760,teal)
txt('bound_task','Bound sector compression',560,770,464,28,ink,True)
circ('quadrants',655,865,44,'E7F4F0',teal,2.0,'Sector_partition')
line('sector_axis_i',611,865,699,865,teal,1.9,False,False,'Sector_partition')
line('sector_axis_j',655,821,655,909,teal,1.9,False,False,'Sector_partition')
txt('criterion','Positive energy',716,822,287,27)
eq('energy_test',719,860,283,31,teal)
line('refine_a',999,881,1034,881,teal,2.5,False,True)
line('refine_b',1034,881,1034,749,teal,2.5,False,True)
line('refine_c',1034,749,958,749,teal,2.5,True,False)
line('coverage_start',875,912,875,953,teal,2.9)
line('coverage_across',875,953,554,953,teal,2.9)
line('coverage_up',554,953,554,810,teal,2.9)
line('coverage_to_mass',554,810,506,810,teal,3.1,True)
txt('coverage','All rows covered',570,911,290,25,teal,True)
txt('refine_label','Partition by load row and wind sector',550,1032,504,26,ref)
txt('refinement_key','Refine',846,730,110,25,teal,True)
txt('fixed_sections','Hold geometry and sections fixed',1073,506,498,28,ink,True)
txt('node_rotation','Joint rotation',1077,562,219,25,ref)
txt('member_rotation','End rotation',1371,562,197,25,ref)
for q,y,col in [(2,652,teal),(3,743,plum)]:
    G='Rotations_axis_'+str(q)
    a='joint_phi_'+str(q)
    b='end_psi_'+str(q)
    form[a]=sub('φ',rx('node, '+str(q),'p'))
    form[b]=sub('ψ',rx('e')+rx(', '+str(q),'p'))
    eq(a,1082,y-28,149,29,ink)
    eq(b,1421,y-28,135,29,ink)
    eq('joint_k'+str(q),1278,y-60,98,28,col)
    pts=[[1228,y],[1246,y]]+[[1254+16*j,y+(-1)**(j+1)*10.5] for j in range(10)]+[[1406,y],[1424,y]]
    poly('rotation_spring_'+str(q),pts,col,3,G)
    for j,x in enumerate([1228,1424]):circ('endpoint_'+str(q)+'_'+str(j),x,y,5.2,col,col,1.7,G)
line('branch_cross',1195,784,1453,784,plum,2.6)
line('branch_in',1324,766,1324,784,plum,2.6)
for j,x in enumerate([1195,1453]):
    down('field_'+str(j),x,784,806,plum)
    line('forces_to_diagnostics_'+str(j),x,852,x,878,plum,2.7)
line('combine_fields',1195,878,1453,878,plum,2.7)
down('diagnostic_flow',1324,878,901,plum)
txt('own','Recompute forces',1075,812,241,26,ink,True)
txt('frozen','Freeze forces',1335,812,230,26,ink,True)
txt('diagnostics','Track modes and partition energy',1078,908,492,27)
eq('sensitivity',1075,966,496,30,plum)
guide('common_checks',30,1090,1540)
band('c','Verification and controls',1101,535)
for j,(a,b) in enumerate([('Analytical beams','Spring response'),('Independent solver','Abaqus modes and factors'),('Refinement','Meshes and fatigue grids'),('Arithmetic checks','Mass and force bounds')]):
    x=32+386*j
    if j:line('verification_division_'+str(j),x-7,1167,x-7,1243,light,1.7)
    txt('test_'+str(j),a,x,1161,366,28,ink,True)
    txt('check_'+str(j),b,x,1203,366,25,ref)
guide('output_divider',30,1262,1540)
band('d','Scientific outputs',1271,429)
for j,(x,col,label) in enumerate([(31,blue,'Conditional mass ordering\nand panel selection'),(555,teal,'Stability over all directions\nfor the covered load rows'),(1076,plum,'Direct spring effects, force\nredistribution and modal shifts')]):
    txt('result_'+str(j),label,x,1333,491,28,col,True)
notes="""Figure 1. Structural model, analyses and verification
(a) Sections 2.1 and 2.2 define the geometry, load rows, section catalogue and common qualification. The two C005 projections use C005_T1_edges_projected.csv and C005_T4_edges_projected.csv in the workflow data. They contain 164 and 100 member segments at a common scale. Filled dots indicate the four fixed feet of each support. Members meet at model nodes. The arrows indicate force directions.
(b) The parallel branches follow Sections 2.2 to 2.4. The compression curve uses EndI_N in force_envelopes.csv for D01 X3 with six panels, subsegment 225 and load row 3. The horizontal axis marks zero compression. The same data accompany F09_continuous_direction. The two springs couple joint rotation and member end rotation about the local bending axes in Eq. (1). The sensitivity identity holds for a simple Ritz root. Adjacent stiffness settings also enter the two orders of exchange in Section S7.3.
(c) Section 3 gives the beam solutions, independent tower calculations, mesh comparisons and arithmetic tests.
(d) Sections 4 and 5 link qualified masses and bounds to panel choice, angular coverage to the compression envelope and changes in the critical factor to the two effects of added restraint. Solid arrows denote dependencies. Dashed paths show section repair and angular subdivision."""
(S/'scene.json').write_text(json.dumps(dict(width=1600,height=1440,elements=E,notes=notes),ensure_ascii=False,indent=1),encoding='utf8')
