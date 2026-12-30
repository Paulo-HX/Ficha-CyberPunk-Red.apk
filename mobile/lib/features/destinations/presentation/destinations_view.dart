import 'package:flutter/material.dart';

import '../../../shared/components/module_status_tile.dart';
import '../../../shared/widgets/app_card.dart';

class DestinationsView extends StatelessWidget {
  const DestinationsView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Destinos & Rotas',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Nenhuma API paga é acionada nesta etapa. A pesquisa de destinos (Places API com AutocompleteSessionToken e FieldMask mínimo) e o cálculo de rota serão habilitados somente após aprovação de cotas e validação técnica do mapa.',
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const ModuleStatusTile(
          title: 'Busca de Destinos (PlacesProvider)',
          subtitle: 'Debounce de 400ms e sessão por busca para contenção de custos.',
          stageLabel: 'Contrato',
          isEnabled: false,
        ),
        const ModuleStatusTile(
          title: 'Cálculo de Rotas (DirectionsProvider)',
          subtitle: 'Suporte a preferência sem pedágio e sem rodovia.',
          stageLabel: 'Contrato',
          isEnabled: false,
        ),
      ],
    );
  }
}
