flowchart TD
    A["_physics_process(delta)"] --> B["_update_timers_and_status"]
    B --> C["_update_perception_memory"]
    C --> D["_update_behavior_state"]
    D --> D0["_update_ally_support"]
    D0 --> E["_update_tactical_state_if_needed"]
    E --> F["_execute_tactical_state"]
    F --> G["_update_weapon_mount"]
    G --> H["_update_interaction"]
    H --> I["_update_dialogue"]
    I --> J["_update_bleeding"]
    J --> K["_update_critical_condition"]
    K --> L["_update_muzzle_flash"]
    L --> M["_update_debug_overlay"]

    %% Timers and status
    B --> B1["Actualizar cover blacklist"]
    B1 --> B2["Bajar attack cooldown"]
    B2 --> B3["Bajar tactical_commit_timer"]
    B3 --> B4["Bajar target_memory_timer y pressure_timer"]
    B4 --> B5["Bajar conflict_lost_timer / alert_timer"]
    B5 --> B6["Actualizar speed_multiplier y turn_multiplier segun HEALTHY/WOUNDED/CRITICAL"]

    %% Perception memory
    C --> C1["Buscar hostil visible"]
    C1 --> C2{"Hay hostil visible?"}
    C2 -- "Si" --> C3["Actualizar hostile_target"]
    C3 --> C4["Guardar last_known_threat_position"]
    C4 --> C5["Setear threat_confidence = HIGH"]
    C5 --> C6["Reset target_memory_timer"]
    C2 -- "No" --> C7{"Hay hostile_target previo recordado?"}
    C7 -- "Si" --> C8["Mantener hostile_target temporalmente"]
    C8 --> C9["Usar last_known_threat_position"]
    C9 --> C10["Bajar threat_confidence gradualmente"]
    C7 -- "No" --> C11["Sin amenaza actual"]

    %% High-level behavior
    D --> D1{"Hay hostile_target o amenaza recordada?"}
    D1 -- "No" --> D2{"behavior_state == CONFLICT?"}
    D2 -- "Si" --> D3["Bajar conflict_lost_timer"]
    D3 --> D4{"Timer vencido?"}
    D4 -- "Si" --> D5["Pasar a ALERT"]
    D4 -- "No" --> D6["Seguir en CONFLICT"]
    D2 -- "No" --> D7{"behavior_state == ALERT?"}
    D7 -- "Si" --> D8["Bajar alert_timer"]
    D8 --> D9{"alert_timer vencio?"}
    D9 -- "Si" --> D10["Pasar a CALM"]
    D9 -- "No" --> D11["Seguir en ALERT"]
    D7 -- "No" --> D10
    D1 -- "Si" --> D12{"Hostil visible?"}
    D12 -- "Si" --> D13["Pasar o mantener CONFLICT"]
    D12 -- "No" --> D14["Pasar o mantener ALERT por memoria"]

    %% Tactical state update
    E --> E1{"behavior_state == CALM?"}
    E1 -- "Si" --> E2["tactical_state = PATROL o IDLE"]
    E1 -- "No" --> E3{"tactical_commit_timer > 0?"}
    E3 -- "Si" --> E4["Mantener tactical_state actual"]
    E3 -- "No" --> E5{"behavior_state == ALERT?"}
    E5 -- "Si" --> E6["_decide_alert_tactic"]
    E5 -- "No" --> E7{"behavior_state == CONFLICT?"}
    E7 -- "Si" --> E8["_decide_conflict_tactic"]

    %% ALERT tactics
    E6 --> AL1{"Hay last_known_threat_position?"}
    AL1 -- "No" --> AL2["tactical_state = HOLD_ALERT"]
    AL2 --> AL3["commit 0.6s a 1.0s"]
    AL1 -- "Si" --> AL4{"Distancia a last_known_threat_position > alert_arrival_radius?"}
    AL4 -- "Si" --> AL5["tactical_state = INVESTIGATE"]
    AL5 --> AL6["commit 0.8s a 1.2s"]
    AL4 -- "No" --> AL7["tactical_state = HOLD_ALERT"]
    AL7 --> AL8["Rotar / vigilar zona"]
    AL8 --> AL9["commit 0.8s a 1.4s"]

    %% CONFLICT tactics
    E8 --> CF1{"hostile_target valido?"}
    CF1 -- "No" --> CF2["tactical_state = HOLD_ALERT"]
    CF1 -- "Si" --> CF3["Calcular distancia, LoS, cover usable, presion recibida"]

    CF3 --> DIST1{"distance > advance_threshold?"}
    DIST1 -- "Si" --> DIST2["Fuera de zona estable"]
    DIST1 -- "No" --> DIST3{"distance < retreat_threshold?"}
    DIST3 -- "Si" --> DIST4["Demasiado cerca"]
    DIST3 -- "No" --> DIST5["Dentro de zona estable"]

    DIST4 --> CF4["tactical_state = RETREAT_SHORT"]
    CF4 --> CF5["commit 0.5s a 0.9s"]

    DIST5 --> CF6{"Tiene LoS aceptable?"}
    CF6 -- "Si" --> CF7{"Tiene cover usable?"}
    CF7 -- "Si" --> CF8["tactical_state = HOLD_AND_FIRE"]
    CF8 --> CF9["commit 1.0s a 1.8s"]
    CF7 -- "No" --> CF10["tactical_state = HOLD_AND_FIRE"]
    CF10 --> CF11["commit 0.7s a 1.3s"]

    DIST2 --> CF12["tactical_state = ADVANCE"]
    CF12 --> CF13["commit 0.6s a 1.0s"]

    CF6 -- "No" --> CF14{"No tiene LoS hace rato?"}
    CF14 -- "Si" --> CF15{"Hay cover buena disponible?"}
    CF15 -- "Si" --> CF16["tactical_state = SEEK_COVER"]
    CF16 --> CF17["commit hasta llegar o fallar"]
    CF15 -- "No" --> CF18["tactical_state = REPOSITION_FOR_LOS"]
    CF18 --> CF19["commit 0.4s a 0.8s"]
    CF14 -- "No" --> CF20["tactical_state = HOLD_AND_FIRE"]
    CF20 --> CF21["commit 0.8s a 1.4s"]

    %% Execute tactical state
    F --> F1{"NPC muerto?"}
    F1 -- "Si" --> F2["Frenar y salir"]
    F1 -- "No" --> F3{"CRITICAL y no puede arrastrarse?"}
    F3 -- "Si" --> F4["Frenar y salir"]
    F3 -- "No" --> F4A{"CALM y assist_target valido?"}
    F4A -- "Si" --> F4B["_execute_assist_state"]
    F4A -- "No" --> F5{"tactical_state"}

    F5 -- "PATROL" --> XP1["_execute_patrol_state"]
    F5 -- "IDLE" --> XI1["_execute_idle_state"]
    F5 -- "INVESTIGATE" --> XINV1["_execute_investigate_state"]
    F5 -- "HOLD_ALERT" --> XHA1["_execute_hold_alert_state"]
    F5 -- "ADVANCE" --> XA1["_execute_advance_state"]
    F5 -- "SEEK_COVER" --> XSC1["_execute_seek_cover_state"]
    F5 -- "REPOSITION_FOR_LOS" --> XR1["_execute_reposition_for_los_state"]
    F5 -- "HOLD_AND_FIRE" --> XHF1["_execute_hold_and_fire_state"]
    F5 -- "RETREAT_SHORT" --> XRT1["_execute_retreat_short_state"]

    %% HOLD_AND_FIRE
    XHF1 --> HF1["Frenar movimiento o reducirlo al minimo"]
    HF1 --> HF2["Rotar hacia hostile_target"]
    HF2 --> HF3{"Target visible o LoS aceptable?"}
    HF3 -- "No" --> HF4["Mantener orientacion<br/>No moverse salvo fin de commit"]
    HF3 -- "Si" --> HF5{"Dentro de cono de aim flexible?"}
    HF5 -- "No" --> HF6["Seguir rotando"]
    HF5 -- "Si" --> HF7["_try_conflict_attack<br/>con aim/cadencia relajados"]
    HF7 --> HF8["Mantener posicion hasta fin de commit o perdida grave de ventaja"]

    %% ADVANCE
    XA1 --> A1{"Hay hostile_target o last_known_threat_position?"}
    A1 -- "No" --> A2["Salir"]
    A1 -- "Si" --> A3["Moverse hacia posicion de amenaza"]
    A3 --> A4["No reevaluar cover durante commit salvo emergencia"]
    A4 --> A5{"Obtiene LoS buena y entra en rango estable?"}
    A5 -- "Si" --> A6["Corte temprano a HOLD_AND_FIRE"]
    A5 -- "No" --> A7["Seguir ADVANCE"]

    %% SEEK_COVER
    XSC1 --> SC1{"Tiene cover_target valido?"}
    SC1 -- "No" --> SC2["Intentar adquirir uno"]
    SC2 --> SC3{"Consiguio cover?"}
    SC3 -- "No" --> SC4["Fallback a REPOSITION_FOR_LOS o ADVANCE"]
    SC3 -- "Si" --> SC5["Moverse a cover"]
    SC1 -- "Si" --> SC5
    SC5 --> SC6{"Llego a cover?"}
    SC6 -- "No" --> SC7["Seguir moviendose"]
    SC6 -- "Si" --> SC8["Pasar a HOLD_AND_FIRE en proxima decision o corte temprano"]
    SC7 --> SC9{"Se atasco o cover invalida?"}
    SC9 -- "Si" --> SC10["Blacklist temporal + limpiar cover_target + terminar commit"]

    %% REPOSITION_FOR_LOS
    XR1 --> R1["Elegir offset lateral o pequeño peek"]
    R1 --> R2["Moverse corto, no muy lejos"]
    R2 --> R3{"Recupero LoS?"}
    R3 -- "Si" --> R4["Corte temprano a HOLD_AND_FIRE"]
    R3 -- "No" --> R5["Esperar fin de commit"]
    R5 --> R6["En proxima decision: volver a evaluar"]

    %% RETREAT_SHORT
    XRT1 --> RT1["Retroceder una distancia corta"]
    RT1 --> RT2["Priorizar separacion, no huida infinita"]
    RT2 --> RT3["Rotar hacia enemigo mientras retrocede si es posible"]
    RT3 --> RT4{"Recupero distancia segura?"}
    RT4 -- "Si" --> RT5["Corte temprano a HOLD_AND_FIRE o SEEK_COVER"]

    %% Relaxed attack
    HF7 --> AT1{"Puede atacar?"}
    AT1 -- "No" --> AT2["Salir"]
    AT1 -- "Si" --> AT3{"Target valido, vivo y hostil?"}
    AT3 -- "No" --> AT2
    AT3 -- "Si" --> AT4{"Distancia <= attack_range?"}
    AT4 -- "No" --> AT2
    AT4 -- "Si" --> AT5{"LoS requerida y no hay LoS?"}
    AT5 -- "Si" --> AT2
    AT5 -- "No" --> AT6{"Aim dentro de cono flexible?"}
    AT6 -- "No" --> AT2
    AT6 -- "Si" --> AT7{"Cooldown <= 0?"}
    AT7 -- "No" --> AT2
    AT7 -- "Si" --> AT8["Disparar"]
    AT8 --> AT9["Setear cooldown mas corto y natural"]
    AT9 --> AT10["Si sigue en HOLD_AND_FIRE:<br/>permitir cadencia sostenida"]

    %% Reaction to bullet impact
    IMP1["apply_bullet_impact(hit_position, shot_direction, attacker)"] --> IMP2["_register_incoming_attack"]
    IMP2 --> IMP3{"attacker valido y hostil?"}
    IMP3 -- "Si" --> IMP4["hostile_target = attacker"]
    IMP4 --> IMP5["last_known_threat_position = attacker.global_position"]
    IMP5 --> IMP5A["target_memory_timer = full<br/>threat_confidence = 1<br/>pressure_timer = full"]
    IMP5A --> IMP6["behavior_state = CONFLICT"]
    IMP6 --> IMP7["Forzar reevaluacion tactica"]
    IMP7 --> IMP8{"Muy herido o muy expuesto?"}
    IMP8 -- "Si" --> IMP9["Preferir SEEK_COVER o RETREAT_SHORT"]
    IMP8 -- "No" --> IMP10["Permitir HOLD_AND_FIRE / ADVANCE"]
    IMP3 -- "No" --> IMP11["last_known_threat_position = fallback"]
    IMP11 --> IMP11A["target_memory_timer parcial<br/>pressure_timer = full"]
    IMP11A --> IMP12["Pasar a ALERT o mantener ALERT/CONFLICT"]
    IMP9 --> IMP13["_apply_bullet_damage"]
    IMP10 --> IMP13
    IMP12 --> IMP13
    IMP13 --> IMP14["_refresh_condition"]
    IMP14 --> IMP15{"HP <= 0?"}
    IMP15 -- "Si" --> IMP16["_die"]
