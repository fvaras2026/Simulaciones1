delimiter ;
drop procedure if exists avaluo30.cat_crea_conjunto_recalc_av_ex;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.cat_crea_conjunto_recalc_av_ex(
    p_id_catastro int
)
modifies sql data
proc_label:
begin
    if avaluo30.tarea_cerrada(p_id_catastro, '0', 'cat_crea_conjunto_recalc_av_ex') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_catastro, '0', 'cat_crea_conjunto_recalc_av_ex');

    insert into av30_catastro_ext.predio_avaluo_exento_recalc (
        id_catastro,
        rol
    )
    select p.id_catastro,
           p.rol
      from av30_catastro.catastro c
      join av30_proceso.eac eac
            on eac.eac = c.eac
      join av30_catastro.predio p
            on p.id_catastro = c.id
     where c.id = p_id_catastro
       and exists (select 1
                     from av30_catastro.predio_exencion pe
                    where pe.id_catastro = c.id
                      and pe.rol = p.rol
                      and pe.ano_exencion = eac.ano - 1);

    call avaluo30.cierra_tarea(p_id_catastro, '0', 'cat_crea_conjunto_recalc_av_ex');
end;
//

delimiter ;
