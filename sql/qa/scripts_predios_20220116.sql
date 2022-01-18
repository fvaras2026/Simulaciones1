update sim_linea 
   set factor_frente_fondo = 1, 
       factor_superficie_general = 1, 
       factor_superficie_particular = null, 
       valor_unitario = null 
 where id_simulacion = 42 
   and tipo_terreno = 1;

commit;

call calcula_factor_frente_fondo(42);
call calcula_factor_superficie(42);

commit;

    update sim_linea lin
      join sim_predio pre
            on pre.id_simulacion = 42
           and pre.rol = lin.rol
      join simulacion sim
            on sim.id = 42
      left join area_homogenea aho
            on aho.id_simulacion = 42
           and aho.cod_comuna = pre.cod_comuna_actual
           and aho.cod_ah = lin.cod_ah
       set lin.factor_comuna_ah  = coalesce(aho.factor, 1),
           lin.valor_unitario    = round(round(aho.valor_uf * coalesce(aho.factor, 1) * sim.factor_linea_terreno * sim.uf) * sim.ipc_desde_creacion)
     where lin.id_simulacion = 42
       and lin.tipo_terreno = 1;

commit;
