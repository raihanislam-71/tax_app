import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/widgets/app_background_scaffold.dart';
import '../widgets/documents_tab_body.dart';

class DocumentsView extends StatelessWidget {
  const DocumentsView({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppBackgroundScaffold(
      backgroundAsset: AppAssets.homepageBg,
      body: DocumentsTabBody(),
    );
  }
}
