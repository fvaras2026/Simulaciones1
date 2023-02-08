select 'id_proceso', 
       'rol_predio',
       'rol_bien_comun',
       'factor_prorrateo'

union all

select * 
  from (
select b.id_proceso, 
       b.rol_predio,
       b.rol_bien_comun,
       b.factor_prorrateo
  from avaluo20.v_ultima_simulacion s
  join avaluo20.bien_comun b on b.id_proceso = s.id_catastro
 order by b.rol_predio,
       b.rol_bien_comun) t

  into outfile 'export/catastro/bienes_comunes.csv' 
fields terminated by ';'
 lines terminated by '\n';
 
