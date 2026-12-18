function export_figures_emf(names)

here=fileparts(mfilename('fullpath'));stage=fileparts(fileparts(here));
if nargin==0
 names={'F01_workflow','F02_geometry_coverage','F03_mass_certificates',...
  'F04_new_domain_bounds','F05_physical_restraint','F06_cross_intervention',...
  'F07_dual_axis_mechanisms','F08_independent_validation',...
  'F10_common_mass_intervals','F11_panel_selection','F12_search_and_qualification'};
end
for j=1:numel(names)
 if strcmp(names{j},'F01_workflow')
  assert(isfile(fullfile(stage,'figures','F01_workflow','F01_workflow.emf')));continue;
 end
 p=fullfile(stage,'figures',names{j},[names{j} '.fig']);
 f=openfig(p,'invisible');assert(isempty(findall(f,'Type','image')));
 out=fullfile(stage,'figures',names{j},[names{j} '.emf']);
 print(f,out,'-dmeta','-painters');close(f);
 info=dir(out);assert(info.bytes>100);
 receipt=struct('MATLAB',version,'SourceFIG',p,'OutputEMF',out,...
  'Method','Windows MATLAB print -dmeta -painters from a reopened native figure',...
  'Bytes',info.bytes,'NoFormatRenaming',true);
 fid=fopen(fullfile(stage,'figures',names{j},'emf_export_receipt.json'),'w','n','UTF-8');
 fprintf(fid,'%s',jsonencode(receipt,PrettyPrint=true));fclose(fid);disp(receipt);
end
end
