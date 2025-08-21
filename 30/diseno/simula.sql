-- generacion de objetos param_proceso y proceso

-- sql/param_proceso/
procedure copia_param_proceso(
    p_id_param_proceso_base int, 
    out p_id_param_proceso_creado int
)

-- python
def copia_param_proceso(
    cursor,
    id_param_proceso_base int,
    nombre_nuevo str,
    columnas_a_modificar dict
) returns int # retorna id param_proceso creado

-- sql/proceso/
procedure crea_proceso(
    p_id_param_proceso int, 
    out p_id_param_proceso_creado int
)

procedure copia_proceso(
    p_id_proceso_base int, 
    p_id_param_proceso int, 
    out p_id_param_proceso_creado int
)

-- python
def crea_proceso(
    cursor,
    id_param_proceso int, 
    columnas_a_modificar dict
) returns int # retorna id proceso creado

def copia_proceso(
    cursor,
    id_proceso_base int,
    id_param_proceso int, 
    columnas_a_modificar dict
) returns int # retorna id proceso creado

-- generacion de conjuntos de predios

-- la creacion es simple, por ahora manejamos insert directo

-- completa un conjunto de predios con predios hijos, y bienes comunes
procedure completa_conjunto_predios(
    p_id_conjunto_predios int,
    p_id_catastro int
)

-- procesamiento

-- sql/reavaluo/
procedure reav_procesa(
    p_id_proceso int
)

procedure reav_procesa_por_comuna(
    p_id_proceso int
)

procedure reav_procesa_todo(
    p_id_proceso int
)
