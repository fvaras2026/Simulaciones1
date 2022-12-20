select 'simulación',
       'EAC',
       '# predios',
       'avalúo vigente',
       'avalúo simulado',
       'avalúo terreno vigente',
       'avalúo terreno simulado',
       'avalúo construcción vigente',
       'avalúo construcción simulado',
       'avalúo vigente (ajustado)',
       'avalúo simulado (ajustado)',
       'avalúo terreno vigente (ajustado)',
       'avalúo terreno simulado (ajustado)',
       'avalúo construcción vigente (ajustado)',
       'avalúo construcción simulado (ajustado)'

 union all

select *
  from (
select av.simulacion,
       av.eac,
       av.cnt,
       av.av_total_vigente,              -- fila 12, vigente
       av.av_total,                      -- fila 12, reavaluo, con error 0.00000015% en prueba
       av.av_terreno_vigente,            -- fila 13, vigente
       av.av_terreno,                    -- fila 13, reavaluo
       av.av_construccion_vigente,       -- fila 14, vigente
       av.av_construccion,               -- fila 14, reavaluo
       av.av_total_vigente_ajust,        -- avaluo vigente ajustado
       av.av_total_ajust,                -- reavaluo ajustado
       av.av_terreno_vigente_ajust,      -- avaluo terreno vigente ajustado
       av.av_terreno_ajust,              -- reavaluo terreno ajustado
       av.av_construccion_vigente_ajust, -- avaluo construccion vigente ajustado
       av.av_construccion_ajust          -- reavaluo construccion ajustado
  from avaluo20.v_impacto_avaluo_nac av) t
 
  into outfile 'export/impacto_avaluo_nac.csv' 
fields terminated by ';' 
 lines terminated by '\n';
