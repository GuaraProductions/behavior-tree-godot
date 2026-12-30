# Behavior Tree na Godot (LimboAI)

> Projeto de estudo e demonstração de **Behavior Trees** na **Godot Engine** usando **LimboAI**, construído como uma demo 3D estilo *survival horror* com câmeras fixas, aliado controlado por IA, zumbis, chefe (*Tyrant*), inventário, portas com transição e diálogos.

**Versão do Godot:** Godot 4.8 (`Forward Plus` + `Jolt Physics` + `LimboAI 1.9.0 GDExtension`)

![Demo 3D de Behavior Trees com câmeras fixas](docs/media/demo-3d.png)

## Sobre o projeto

Este repositório reúne o código-fonte de uma demo 3D de *survival horror* criada para demonstrar o uso prático de **Behavior Trees** e **Blackboards** com o plugin **LimboAI** na Godot Engine.

O projeto já inclui a **GDExtension oficial do LimboAI 1.9.0 para Godot 4.8** em [`addons/limboai/`](addons/limboai/), permitindo abrir e rodar tudo diretamente na Godot 4.8 padrão.

> **Atenção:** o projeto ainda está em desenvolvimento e pode conter comportamentos incompletos — contribuições e *pull requests* são bem-vindos!

### Capturas de tela

| Inventário estilo *survival horror* | Zumbis com Behavior Tree | Chefe (*Tyrant*) |
| --- | --- | --- |
| ![Inventário](docs/media/inventario.png) | ![Zumbis](docs/media/zumbis.png) | ![Tyrant](docs/media/tyrant.png) |

## Controles

| Ação | Teclado / Mouse |
| --- | --- |
| Movimentação | `W` `A` `S` `D` ou setas direcionais |
| Correr | `Shift` |
| Interagir / Pegar itens | `E` |
| Ligar / desligar lanterna | `F` |
| Mirar | Botão direito do mouse |
| Atirar | Botão esquerdo do mouse |

## Estrutura do projeto

- [`project.godot`](project.godot) — configuração do projeto (Godot 4.8, `Jolt Physics`, inputs e diretórios de tasks/árvores do LimboAI)
- [`demo_3d/Scene/Scene.tscn`](demo_3d/Scene/Scene.tscn) ([`scene.gd`](demo_3d/Scene/scene.gd)) — cena principal da demo 3D
- [`demo_3d/Player/Player.tscn`](demo_3d/Player/Player.tscn) ([`Player.gd`](demo_3d/Player/Player.gd)) — personagem jogável 3D
- [`demo_3d/NPC/AllySoldier.tscn`](demo_3d/NPC/AllySoldier.tscn) ([`AllySoldier.gd`](demo_3d/NPC/AllySoldier.gd)) — aliado controlado por Behavior Tree
- [`demo_3d/Enemy/Zombie.tscn`](demo_3d/Enemy/Zombie.tscn) ([`ZombieBtree.tres`](demo_3d/Enemy/ZombieBtree.tres)) e [`demo_3d/Enemy/Boss/Tyrant.tscn`](demo_3d/Enemy/Boss/Tyrant.tscn) ([`TyrantBTree.tres`](demo_3d/Enemy/Boss/TyrantBTree.tres)) — inimigos com Behavior Trees e Blackboards
- [`demo_3d/Helipad/`](demo_3d/Helipad/) — heliporto a céu aberto com céu estrelado ([`NightSky.gdshader`](demo_3d/Helipad/NightSky.gdshader)), refletores externos, cercas metálicas (CC0 *Metal Fence* por Quaternius), sinalizadores de emergência animados ([`Flare.tscn`](demo_3d/Helipad/Flare.tscn)) e árvores ao redor (CC0 *Tree* por Zsky)
- [`demo_3d/ai/tasks/`](demo_3d/ai/tasks/) — tasks customizadas de Behavior Tree em GDScript (`Patrol`, `PursuePathfinding`, `FaceTarget3D`, `GrabPlayer`, `SwitchState`, `ZombieIsInRange`, entre outras)
- [`demo_3d/Areas/`](demo_3d/Areas/) e [`demo_3d/Door/`](demo_3d/Door/) — áreas de transição de câmera fixa, hurtboxes, coleta de itens e portas
- [`demo_3d/UI/Inventory.tscn`](demo_3d/UI/Inventory.tscn) e [`demo_3d/Resources/`](demo_3d/Resources/) — sistema de inventário, armas e chaves
- [`dialogues/`](dialogues/) — arquivos de diálogo integrados ao plugin `dialogue_manager`
- [`addons/limboai/`](addons/limboai/), [`addons/debug_draw_3d/`](addons/debug_draw_3d/) e [`addons/dialogue_manager/`](addons/dialogue_manager/) — extensões e plugins utilizados

## Como executar

1. Clone o repositório:
   ```bash
   git clone https://github.com/GuaraProductions/behavior-tree-godot.git
   ```
2. Abra a **Godot 4.8**, clique em **Importar** e selecione [`project.godot`](project.godot).
3. Pressione `F5` para executar [`demo_3d/Scene/Scene.tscn`](demo_3d/Scene/Scene.tscn).

## Licença

O código-fonte do projeto está licenciado sob a licença MIT. Veja [`LICENSE`](LICENSE) para mais detalhes.
