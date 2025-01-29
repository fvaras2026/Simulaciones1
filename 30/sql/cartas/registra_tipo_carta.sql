use avaluo30;

delimiter ;
drop procedure if exists avaluo30.registra_tipo_carta;
drop procedure if exists avaluo30.registra_tipo_carta_pais;

delimiter //

create 
-- definer = jnavarro 
procedure registra_tipo_carta_pais(
    p_id_proceso int
) modifies sql data
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select codigo
       from av30_general.comuna
      order by 1;
    declare continue handler for not found set l_done = true;

    open l_cur_comuna;
    read_loop: 
    loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        if not comuna_por_procesar(l_cod_comuna) then
            iterate read_loop;
        end if;

        call registra_tipo_carta(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create procedure registra_tipo_carta(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'registra_tipo_carta') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'registra_tipo_carta');

    insert into av30_simulacion.carta(
           id_proceso,
           rol,
           tipo_carta)
    select s.id,
           p.rol,
           t.tipo_carta
      from av30_proceso.proceso s
      join av30_proceso.eac eac
            on eac.eac = s.eac
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.tipo in ('RI', 'RP') 
           and p.cod_comuna = p_cod_comuna
           -- and p.ano_vigencia_desde < eac.ano
           -- para filtrar por comuna
           -- and p.cod_comuna = '01101'
      left join av30_simulacion.cuota_semestral c -- contribuciones simulacion
            on c.id_proceso = s.id
           and c.rol = p.rol
           and c.cuota = 1
      left join av30_catastro.catastro_cuota cc
            on cc.id_catastro = s.id_catastro
           and cc.activo = 1 
      left join av30_catastro.cuota c0
            on c0.id_catastro_cuota = cc.id
           and c0.rol = p.rol
           and c0.num_cuota = 1
      join av30_general.tipo_carta t
            on t.serie = eac.serie
           and t.es_futuro            = case when p.ano_vigencia_desde >= eac.ano then 1 else 0 end
           -- TODO: parametrizar 2734, que corresponde a $ 2000 en moneda 2018/1
           and t.es_afecto_simulacion = case when coalesce(c.total, 0) > 0 then 1 else 0 end
           -- and (t.es_afecto_vigente       is null or (coalesce(t.es_afecto_vigente,       0) = case when coalesce(c0.total, 0) > 2734 then 1 else 0 end))
           and (t.es_afecto_vigente       is null or (coalesce(t.es_afecto_vigente,       0) = case when coalesce(c0.total, 0) > 0 then 1 else 0 end))
           and (t.alza_gradual_simulacion is null or (coalesce(t.alza_gradual_simulacion, 0) = case when c.alza_gradual_aplica = 1 then 1 else 0 end))
     where s.id = p_id_proceso;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'registra_tipo_carta');
end;
//

delimiter ;
