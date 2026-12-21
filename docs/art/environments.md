# Ambientes

| Lugar | Estado |
|---|---|
| Menu inicial | Candidato V2 em `scenes/menu/tela_inicial.tscn`, arte em `assets/art/menu/inicial_v2/`. Aceite visual pendente |
| Quitinete | Candidato V1 em `scenes/casa`, com `CompositorMoradia`. A correção V1.1 apoia as caixas no piso e separa os potes. Rollback: `quitinete_vazia.png`. `quitinete.png` e `quitinete_noite.png` não são referenciados. Aceite visual pendente |
| Apartamento e casa | Estrutura e mobília candidatas no laboratório `scenes/dev/laboratorio_moradias.tscn`. Fora do fluxo jogável |
| Introdução | Na quitinete jogável (`CinematicaChegada` + chegada de `Moradores`). `scenes/mudanca` é rollback |
| Escritório do expediente | Integrado em `ui/ambiente_trabalho.gd`, uma sala para a jornada |
| Home office | Mesma jornada, com retrato no monitor durante conversa |
| Entrevista | Fundo `assets/art/entrevista/chamada.png`. A placa e a câmera do jogador são preenchidas em tempo real. O entrevistador é `FiguraPersonagem` |
| Celular | Candidato V3 em `assets/art/ui/celular_v3/`. Rollback: `assets/art/celular/`. Aceite visual pendente |
| Pets | Candidato V2 em `assets/art/pets/v2/`. Rollback em `assets/art/pets/*.png`. Aceite visual pendente |
| Escritórios por tipo de empresa | Só texto e regra de vaga. Não há cenário próprio de banco, startup, consultoria ou big tech |
| Evolução da casa e do setup | Candidato visual de mobília modular no laboratório. Apps Imóveis e Casa continuam desligados. Sem compra |
| Veículos | Compra e tempo. Sem sprite de carro, moto ou bicicleta |

A direção desses ambientes futuros está em [art-direction.md](art-direction.md). O candidato das moradias está em [moradias.md](moradias.md).
