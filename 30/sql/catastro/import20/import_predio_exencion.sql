insert into av30_catastro.predio_exencion(
       id_proceso,
       rol,
       cod_exencion,
       ano_exencion,
       factor_exencion)

select c.id,
       p.rol,
       p.cod_exencion1,
       p.ano_exencion1,
       p.factor_exencion1
  from avaluo20.v_ultima_simulacion s 
  join avaluo20.predio p on p.id_proceso = s.id_catastro
  cross join avaluo30.v_ultimo_catastro c
 where p.cod_exencion1 is not null;

insert into av30_catastro.predio_exencion(
       id_proceso,
       rol,
       cod_exencion,
       ano_exencion,
       factor_exencion)

select c.id,
       p.rol,
       p.cod_exencion2,
       p.ano_exencion2,
       p.factor_exencion2
  from avaluo20.v_ultima_simulacion s 
  join avaluo20.predio p on p.id_proceso = s.id_catastro
  cross join avaluo30.v_ultimo_catastro c
 where p.cod_exencion2 is not null;
