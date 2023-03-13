insert into av30_catastro.bien_comun(
    id_proceso,
    rol_predio,
    rol_bien_comun,
    factor_prorrateo)
 
select 
    c.id,
    b.rol_predio,
    b.rol_bien_comun,
    b.factor_prorrateo
  from avaluo20.v_ultima_simulacion s 
  join avaluo20.bien_comun b on b.id_proceso = s.id_catastro
  cross join avaluo30.v_ultimo_catastro c;
