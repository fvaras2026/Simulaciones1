insert into avaluo30.contribucion_cuota(
       id_proceso,
       rol,
       num_cuota,
       contribucion_neta,
       sobretasa,
       adicional,
       cuota_pago)
select ca.id,
       c.rol,
       1, -- num_cuota
       c.cuota_neta1,
       c.cuota_sobretasa1,
       c.cuota_adicional1,
       c.cuota1
  from avaluo20.v_ultima_simulacion s 
  join avaluo20.contribucion c on c.id_proceso = s.id_catastro
  cross join avaluo30.v_ultimo_catastro ca;

insert into avaluo30.contribucion_cuota(
       id_proceso,
       rol,
       num_cuota,
       contribucion_neta,
       sobretasa,
       adicional,
       cuota_pago)
select ca.id,
       c.rol,
       2, -- num_cuota
       c.cuota_neta2,
       c.cuota_sobretasa2,
       c.cuota_adicional2,
       c.cuota2
  from avaluo20.v_ultima_simulacion s 
  join avaluo20.contribucion c on c.id_proceso = s.id_catastro
  cross join avaluo30.v_ultimo_catastro ca;
