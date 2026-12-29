/// Macro-regiões do Brasil para composição dos feriados escolares regionais.
enum BrazilRegion {
  nordeste('Nordeste', 'NE', 'Recife, Salvador, Fortaleza'),
  sudeste('Sudeste', 'SE', 'SP, RJ, Belo Horizonte'),
  sul('Sul', 'SUL', 'POA, Curitiba, Floripa'),
  norte('Norte', 'NO', 'Belém, Manaus, Macapá'),
  centroOeste('Centro-Oeste', 'CO', 'Brasília, Goiânia, Campo Grande');

  const BrazilRegion(this.label, this.shortCode, this.sampleCities);

  final String label;
  final String shortCode;
  final String sampleCities;
}

/// Rede escolar de referência para calendários de feriados e recessos.
enum SchoolNetwork {
  federal('Federal (IFs)', 'IF', 'Inclui servidor público'),
  municipal('Municipal', 'Mun', 'Inclui feriados locais');

  const SchoolNetwork(this.label, this.shortCode, this.description);

  final String label;
  final String shortCode;
  final String description;
}
