import 'package:flutter_test/flutter_test.dart';
import 'package:jnana_app/domain/models/knowledge_models.dart';

void main() {
  test('KnowledgeEntry maps artwork by domain cleanly', () {
    const entry = KnowledgeEntry(
      id: 't1',
      title: 'Test',
      script: '',
      tradition: 'Vedic',
      type: 'Scripture',
      domain: 'Cosmology & Physics',
      author: 'Test',
      era: '1500 BCE',
      yearSort: -1500,
      rigor: 'Verified',
      featured: false,
      summary: 'Summary',
    );
    expect(entry.artworkAsset, 'assets/images/cosmology.jpg');
  });
}
