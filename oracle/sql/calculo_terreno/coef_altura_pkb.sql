create or replace package body avl_calculo.coef_altura_pkg as

function usa_coeficiente_altura(
    p_id_calculo integer 
) return integer is
    l_usa_coeficiente integer;
begin
    l_usa_coeficiente := avl_calculo.calculo_pkg.usa_coeficiente(
                            p_id_calculo,
                            'T',
                            'altura');
    return l_usa_coeficiente;
end usa_coeficiente_altura;

procedure calcula_coeficiente_altura(
    p_id_calculo integer
) is 
begin
    if usa_coeficiente_altura(p_id_calculo) > 0 then
        do_calcula_coeficiente_altura(p_id_calculo);
    end if;
end calcula_coeficiente_altura;

procedure do_calcula_coeficiente_altura(
    p_id_calculo integer
) is 
begin
    insert into avl_calculo.linea_coeficiente (
           id_calculo,
           rol_cnp,
           tipo_linea,
           linea,
           cod_coeficiente,
           coeficiente)
    select c.id,
           l.rol_cnp,
           l.tipo_linea,
           l.linea,
           'ALTRA',
           round(f.coeficiente, 2)
      from avl_calculo.calculo c
      join avl_param.parametros parm
            on parm.id = c.id_parametros
      join avl_proceso.linea l
            on l.id_proceso = c.id_proceso
           and l.tipo_terreno = 1
      join avl_proceso.predio p
            on p.id_proceso = c.id_proceso
           and p.rol_cnp = l.rol_cnp
      join avl_param_terreno.coef_altura f -- coef altura configurado a nivel de area homogenea
            on f.id_param = parm.id_param_coef_altura
           and f.cod_comuna = p.cod_comuna_cnp
           and f.area_homogenea = l.area_homogenea
           and f.piso_desde <= coalesce(p.piso_maximo, 0) 
           and (f.piso_hasta is null or coalesce(p.piso_maximo, 0) <= f.piso_hasta)
     where c.id = p_id_calculo;

end do_calcula_coeficiente_altura;

end coef_altura_pkg;
/

/*
-- comparacion resultados

-- oracle:
select p.cod_comuna_cnp,
       count(*),
       sum(f.coeficiente)
  from avl_calculo.calculo c
  join avl_proceso.predio p
        on p.id_proceso = c.id_proceso
  join avl_calculo.linea_coeficiente f
        on f.id_calculo = c.id
       and f.rol_cnp = p.rol_cnp
 where c.id = 23
 group by p.cod_comuna_cnp
 order by 1;

-- mysql:
select c.cod_comuna,
       f.cod_factor,
       count(*),
       sum(f.factor)
  from comunas c
  join av30_proceso.proceso s
        on s.id = 451
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
       and p.cod_comuna = c.cod_comuna 
  join av30_simulacion.linea_factor f
        on f.id_proceso = s.id
       and f.rol = p.rol
 group by c.cod_comuna, f.cod_factor 
 order by 1, 2; 
*/