delimiter ;
drop procedure if exists calcula_factor_depreciacion;

delimiter //
create procedure calcula_factor_depreciacion(
    p_id_simulacion int
) modifies sql data
begin
    -- Calcula factor de depreciacion, SIM_LINEA.FACTOR_DEPRECIACION (default 1)
    -- si LINEA.ANO_CONSTRUCCION < EAC.ANO
    --    SIM_LINEA.FACTOR_DEPRECIACION = 1 - min(CLASE.MAX_DEPRECIACION, (EAC.ANO - LINEA.ANO_CONSTRUCCION) * CLASE.DEPRECIACION)

    update sim_linea lin
      join simulacion sim
            on sim.id = p_id_simulacion
      join eac
            on eac.eac = sim.eac
      join clase cla
            on cla.id_simulacion = p_id_simulacion
           and cla.cod_clase = lin.cod_clase
       set lin.factor_depreciacion = 1 - least(cla.max_depreciacion / 100, (eac.ano - coalesce(lin.ano_construccion, 0)) * cla.depreciacion / 100)
     where lin.id_simulacion = p_id_simulacion
       -- and lin.tipo = 'CO'
       and lin.tipo_construccion = 1
       and lin.ano_construccion < eac.ano
       -- and lin.ano_construccion > 0
       -- clases P y W (piscinas y pavimento) no se deprecian, segun anexo 3
       and lin.cod_clase not in ('P', 'W')
       -- clases con descripcion 'FALT*' no estan siendo consideradas por Informatica
       and not cla.descripcion like 'FALT%';

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_depreciacion() finalizado');
    commit;
end;
//

delimiter ;
