use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_factor_frente_fondo;
drop procedure if exists avaluo30.calcula_factor_frente_fondo_pais;
drop procedure if exists avaluo30.calcula_factor_frente_fondo_todo;
drop function if exists avaluo30.factor_frente_fondo;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_factor_frente_fondo_pais(
    p_id_proceso int
)
modifies sql data
proc_label:
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select codigo
       from av30_general.comuna
      order by 1;
    declare continue handler for not found set l_done = true;

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call calcula_factor_frente_fondo(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create
-- definer = jnavarro 
procedure calcula_factor_frente_fondo(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    -- Calcula factor corrector frente/fondo, SIM_LINEA.FACTOR_FRENTE_FONDO (default 1)
    -- si:
    --     SIM_PREDIO.TIPO not in ('BC' (bien comun), 'CO' (copropiedad), 'PA' (parte de un terreno compuesto))
    --     and predio con solo una linea de terreno
    --     and SIM_PREDIO.SUPERFICIE <= 2 * COMUNA_AREA_HOMOGENEA.SUPERFICIE_MAXIMA
    --     and SIM_LINEA.FRENTE > 0
    -- entonces:
    --     SIM_LINEA.FONDO = int(SUPERFICIE / FRENTE)
    --     SIM_LINEA.CUOC_FRENTE_FONDO = FRENTE / FONDO
    --     SIM_LINEA.FACTOR_FRENTE_FONDO = FACTOR_FRENTE_FONDO.FACTOR,
    --                       donde FACTOR_FRENTE_FONDO.INICIO_CUO <= CUOC_FRENTE_FONDO < FACTOR_FRENTE_FONDO.FIN_CUO)

    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_factor_frente_fondo') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_frente_fondo');

    insert into av30_simulacion.linea_factor (
           id_proceso,
           rol,
           tipo,
           num_linea,
           cod_factor,
           factor_calc)
    select s.id,
           lin.rol,
           lin.tipo,
           lin.num_linea,
           'FREFO',
           round(fff.factor, 2)
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_catastro.predio pre
            on pre.id_catastro = s.id_catastro
           and pre.cod_comuna = p_cod_comuna
           and pre.tipo not in ('BC', 'PA', 'RP')
           and pre.tiene_bien_comun is null
      join av30_proceso.eac eac
            on eac.eac = case when pp.es_simulacion0 = 0 then pp.eac else pre.eac_base end
      join av30_proceso.uso_coeficiente uc 
            on uc.coeficiente = 'FREFO' 
           and uc.serie in ('*', eac.serie)
           and uc.detalle in ('*', eac.detalle)
           and uc.vers = '1'
           and eac.ano between coalesce(uc.ano_inicio, 0) and coalesce(uc.ano_fin, 3000) 
      join av30_catastro.linea lic
            on lic.id_catastro = s.id_catastro
           and lic.rol = pre.rol
           and lic.tipo_terreno = 1
      join av30_simulacion.linea lin
            on lin.id_proceso = s.id
           and lin.rol = lic.rol
           and lin.tipo = lic.tipo
           and lin.num_linea = lic.num_linea
           and lin.frente is not null
           -- and lin.frente > 0
      join av30_param_terreno.factor_frente_fondo fff
            on fff.id_param = s.id_param_factor_frente_fondo
           and fff.cuociente_desde <= lic.cuoc_frente_fondo
           and (lic.cuoc_frente_fondo < fff.cuociente_hasta or fff.cuociente_hasta is null) 
      join av30_param_terreno.valor_terreno vt
            on vt.id_param = s.id_param_valor_terreno
           and vt.cod_comuna = pre.cod_comuna
           and vt.cod_ah = lin.cod_ah
      -- otras lineas de terreno, para verificar que no haya
      left join av30_catastro.linea lin2
            on lin2.id_catastro = s.id_catastro
           and lin2.rol = lin.rol
           and lin2.tipo_terreno = 1
           and lin2.num_linea != lin.num_linea
      -- left join sne
      --       on sne.id_proceso = s.id
      --      and sne.rol = lin.rol
     where s.id = p_id_proceso
       -- se verifica que superficie del predio no sobrepase el doble 
       -- de la superficie maxima definida para el area homogenea
       and pre.superficie <= 2 * vt.superficie_maxima
       -- se verifica que predio tenga solo una linea de terreno
       and lin2.rol is null
       -- and (s.procesa_solo_sne = 0 or sne.id_proceso is not null)
       ;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_frente_fondo');
end;
//

create
-- definer = jnavarro 
procedure calcula_factor_frente_fondo_todo(
    p_id_proceso int
) modifies sql data
begin
    -- Calcula factor corrector frente/fondo, SIM_LINEA.FACTOR_FRENTE_FONDO (default 1)
    -- si:
    --     SIM_PREDIO.TIPO not in ('BC' (bien comun), 'CO' (copropiedad), 'PA' (parte de un terreno compuesto))
    --     and predio con solo una linea de terreno
    --     and SIM_PREDIO.SUPERFICIE <= 2 * COMUNA_AREA_HOMOGENEA.SUPERFICIE_MAXIMA
    --     and SIM_LINEA.FRENTE > 0
    -- entonces:
    --     SIM_LINEA.FONDO = int(SUPERFICIE / FRENTE)
    --     SIM_LINEA.CUOC_FRENTE_FONDO = FRENTE / FONDO
    --     SIM_LINEA.FACTOR_FRENTE_FONDO = FACTOR_FRENTE_FONDO.FACTOR,
    --                       donde FACTOR_FRENTE_FONDO.INICIO_CUO <= CUOC_FRENTE_FONDO < FACTOR_FRENTE_FONDO.FIN_CUO)

    insert into av30_simulacion.linea_factor (
           id_proceso,
           rol,
           tipo,
           num_linea,
           cod_factor,
           factor_calc)
    select s.id,
           lin.rol,
           lin.tipo,
           lin.num_linea,
           'FREFO',
           round(fff.factor, 2)
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_catastro.predio pre
            on pre.id_catastro = s.id_catastro
           and pre.cod_comuna = p_cod_comuna
           and pre.tipo not in ('BC', 'PA', 'RP')
           and pre.tiene_bien_comun is null
      join av30_proceso.eac eac
            on eac.eac = case when pp.es_simulacion0 = 0 then pp.eac else pre.eac_base end
      join av30_proceso.uso_coeficiente uc 
            on uc.coeficiente = 'FREFO' 
           and uc.serie in ('*', eac.serie)
           and uc.detalle in ('*', eac.detalle)
           and uc.vers = '1'
           and eac.ano between coalesce(uc.ano_inicio, 0) and coalesce(uc.ano_fin, 3000) 
      join av30_catastro.linea lic
            on lic.id_catastro = s.id_catastro
           and lic.rol = pre.rol
           and lic.tipo_terreno = 1
      join av30_simulacion.linea lin
            on lin.id_proceso = s.id
           and lin.rol = lic.rol
           and lin.tipo = lic.tipo
           and lin.num_linea = lic.num_linea
           and lin.frente is not null
      join av30_param_terreno.factor_frente_fondo fff
            on fff.id_param = s.id_param_factor_frente_fondo
           and fff.cuociente_desde <= lic.cuoc_frente_fondo
           and (lic.cuoc_frente_fondo < fff.cuociente_hasta or fff.cuociente_hasta is null) 
      join av30_param_terreno.valor_terreno vt
            on vt.id_param = s.id_param_valor_terreno
           and vt.cod_comuna = pre.cod_comuna
           and vt.cod_ah = lin.cod_ah
      -- otras lineas de terreno, para verificar que no haya
      left join av30_catastro.linea lin2
            on lin2.id_catastro = s.id_catastro
           and lin2.rol = lin.rol
           and lin2.tipo_terreno = 1
           and lin2.num_linea != lin.num_linea
     where s.id = p_id_proceso
       -- se verifica que superficie del predio no sobrepase el doble 
       -- de la superficie maxima definida para el area homogenea
       and pre.superficie <= 2 * vt.superficie_maxima
       -- se verifica que predio tenga solo una linea de terreno
       and lin2.rol is null
       -- and (s.procesa_solo_sne = 0 or sne.id_proceso is not null)
       ;
end;
//

/* TODO: actualizar y reponer, la version es anterior a la incorporacion de uso_coeficiente
create 
-- definer = jnavarro 
function factor_frente_fondo(
    p_id_proceso int,
    p_rol varchar(15),
    p_linea int
) returns decimal(5,2) deterministic
begin
    declare l_factor decimal(5,2);

    select fff.factor
      into l_factor
      from av30_proceso.proceso s
      join av30_catastro.linea lin
            on lin.id_catastro = s.id_catastro
           and lin.rol = p_rol
           and lin.tipo_terreno = 1
           and lin.num_linea = p_linea
           and lin.frente is not null
           -- and lin.frente > 0
      join av30_catastro.predio pre
            on pre.id_catastro = s.id_catastro
           and pre.rol = lin.rol
           and pre.tipo not in ('BC', 'PA', 'RP')
           and pre.tiene_bien_comun is null

      join av30_param_terreno.factor_frente_fondo fff
            on fff.id_param = s.id_param_factor_frente_fondo
           and fff.cuociente_desde <= lin.cuoc_frente_fondo
           and (lin.cuoc_frente_fondo < fff.cuociente_hasta or fff.cuociente_hasta is null) 

      join av30_param_terreno.valor_terreno vt
            on vt.id_param = s.id_param_valor_terreno
           and vt.cod_comuna = pre.cod_comuna
           and vt.cod_ah = lin.cod_ah

      -- otras lineas de terreno, para verificar que no haya
      left join av30_catastro.linea lin2
            on lin2.id_catastro = lin.id_catastro
           and lin2.rol = lin.rol
           and lin2.tipo_terreno = 1
           and lin2.num_linea <> lin.num_linea

     where s.id = p_id_proceso
       -- se verifica que superficie del predio no sobrepase el doble 
       -- de la superficie maxima definida para el area homogenea
       and pre.superficie <= 2 * vt.superficie_maxima
       -- se verifica que predio tenga solo una linea de terreno
       and lin2.rol is null;
    
    return l_factor;
end;
//
*/

delimiter ;
