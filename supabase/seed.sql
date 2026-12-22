-- Legacy compatibility only. Studio 1.3 does not read prompt_templates. Do not rerun on an existing project.
insert into public.prompt_templates(type,body) values
('prompt','Legacy placeholder; brief generated in Studio.') ,
('skill','Legacy placeholder; brief generated in Studio.') ,
('agent','Legacy placeholder; brief generated in Studio.') ,
('form','Legacy placeholder; brief generated in Studio.') ,
('sharepoint','Legacy placeholder; brief generated in Studio.') 
on conflict (type) do nothing;
