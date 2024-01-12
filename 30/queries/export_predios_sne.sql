select coalesce(rcc.rol_cnp, sne.rol)
  from av30_param_predio.sne sne
  left join av30_stage.predios_a_eliminar e
        on e.rol = sne.rol
  join av30_general.rol_cambio_comuna rcc 
        on rcc.rol_actual = sne.rol
 where sne.id_proceso = -1         -- 147.872
   and sne.aplica_reavaluo = 1     -- 140.966
   and e.rol is null               -- 140.563
 order by 1
  into outfile 'E:/REAV_SNE_2024/salidas/predios.csv' 
fields terminated by ';' 
 lines terminated by '\n';
