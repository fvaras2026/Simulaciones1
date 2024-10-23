create or replace package avl_catastro.predio_pkg as
    
    /*
    function select_predio(p_rol varchar2, p_fecha date) return avl_catastro.predio@rowtype;

    function select_predio_as_cursor(p_rol varchar2, p_fecha date) return sys_refcursor;

    procedure update_predio();
    */

    procedure update_predio_retroactivo(
        p_rol_cnp                  varchar2,
        p_fecha_modificacion       date,
        p_cod_comuna_actual        varchar2 default null,
        p_manzana_actual           varchar2 default null,
        p_predio_actual            varchar2 default null,
        p_rol_cnp_padre            varchar2 default null,
        p_tipo                     varchar2 default null,
        p_tipo_sne                 varchar2 default null,
        p_tipo_camino              varchar2 default null,
        p_distancia_a_camino       number   default null,
        p_tiene_bien_comun         number   default null,
        p_cod_destino              varchar2 default null,
        p_cod_ubicacion            varchar2 default null,
        p_superficie               number   default null,
        p_superficie_terreno       number   default null,
        p_superficie_construccion  number   default null,
        p_superficie_hijos         number   default null,
        p_volumen_construccion     number   default null,
        p_piso_maximo              number   default null,
        p_otro                     varchar2 default null,
        p_tipo_abandono            varchar2 default null,
        p_anulacion_sobretasa      varchar2 default null,
        p_inicio_periodo_sobretasa number   default null,
        p_fin_periodo_sobretasa    number   default null,
        p_fecha_inicio_vigencia    date     default null,
        p_fecha_fin_vigencia       date     default null
    );

end predio_pkg;
/
