alter table calidad_linea
  add index idx_callin_pk(id_simulacion, rol, num_linea);

alter table comuna_grupo_comunal 
  add index idx_comgrc_cmn (id_simulacion, cod_comuna);

alter table factor_comercial 
  add index idx_faccom_pk(id_simulacion, rol, num_linea);

alter table factor_predio_ah 
  add index idx_facpah(id_simulacion, rol);
