create or replace package body avl_catastro.historia_catastro_pkg as

function select_predio(p_fecha date, p_rol varchar2)
  return sys_refcursor
as
    c sys_refcursor;
begin
    open c for
    select rol_cnp,
           case when tiene_historia = 1 then cod_ubicacion_h else cod_ubicacion end as ubicacion,
           case when tiene_historia = 1 then cod_destino_h   else cod_destino   end as destino,
           case when tiene_historia = 1 then superficie_h    else superficie    end as superficie,
           case when tiene_historia = 1 then otro_h          else otro          end as otro,
           fecha_insert,
           fecha_update,
           fecha_inicio_vigencia,
           fecha_fin_vigencia
      from (
    select row_number() over (
            partition by p.rol_cnp
            order by h.fecha_fin_estado
           ) rownumber,
           p.rol_cnp,
           h.cod_ubicacion cod_ubicacion_h,
           p.cod_ubicacion,
           h.cod_destino cod_destino_h,
           p.cod_destino,
           h.superficie superficie_h,
           p.superficie,
           h.otro otro_h,
           p.otro,
           p.fecha_insert,
           p.fecha_update,
           p.fecha_inicio_vigencia,
           p.fecha_fin_vigencia
      from avl_catastro.predio p
      left join avl_catastro.predio_historia h
            on h.rol_cnp = p.rol_cnp
           and h.fecha_fin_estado > p_fecha
     where p.rol_cnp = p_rol
       and p.fecha_inicio_vigencia <= p_fecha
       and (p.fecha_fin_vigencia is null or p_fecha < p.fecha_fin_vigencia)
    ) t
    where rownumber = 1;

    return c;
end select_predios;

/*
    procedure registra_modificacion_predio(fecha, columnas, valores):
        columnas: arreglo de varchar2
        valores:  arreglo de valores

    algoritmo:
        - se obtiene el registro con valores validos a la fecha indicada
        - se genera un insert a predio_historia (SQL dinámico) con los valores indicados,
          reemplazando los valores por los indicados en el arreglo de valores,
          para los casos correspondientes 
        - para c/u de las columnas modificadas:
            - se modifican los valores hacia adelante, hasta encontrar un cambio
            - si no se encuentra ningún cambio, se modifica la tabla predio,
              indicando fecha update = '01/01/1900', para no gatillar el trigger

    parece que la alternativa mas simple es soportar update con fecha de vigencia,
    la fecha de vigencia
    usando esto, puede programarse desde un trigger de actualizacion,
    y pasamos a un caso especial cuando fecha_vigencia_estado
*/

end historia_catastro_pkg;
/
