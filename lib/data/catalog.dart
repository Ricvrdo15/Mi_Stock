// Catálogo inicial suministrado por el usuario. No contiene cantidades reales.
const initialSuppliers = ['Agrosuper', 'San Jorge', 'Quesos y lácteos', 'La Reina'];
const unassignedSupplier = 'Sin proveedor';

class CatalogItem {
  final String supplier, category, name, unit;
  const CatalogItem(this.supplier, this.category, this.name, this.unit);
}

const initialCatalog = <CatalogItem>[
  CatalogItem('Agrosuper', 'Fiambres', 'Jamón acaramelado', 'kg'),
  CatalogItem('Agrosuper', 'Fiambres', 'Jamón pierna', 'kg'),
  CatalogItem('Agrosuper', 'Fiambres', 'Jamón colonial', 'kg'),
  CatalogItem('Agrosuper', 'Fiambres', 'Jamón ahumado', 'kg'),
  CatalogItem('Agrosuper', 'Fiambres', 'Pavo acaramelado', 'kg'),
  CatalogItem('Agrosuper', 'Fiambres', 'Pavo cocido', 'kg'),
  CatalogItem('Agrosuper', 'Fiambres', 'Jamón planchado de pollo', 'kg'),
  CatalogItem('Agrosuper', 'Fiambres', 'Jamón sándwich', 'kg'),
  CatalogItem('Agrosuper', 'Embutidos', 'Mortadela ave pimentón', 'kg'),
  CatalogItem('Agrosuper', 'Embutidos', 'Mortadela fina de pollo', 'kg'),
  CatalogItem('Agrosuper', 'Embutidos', 'Jamonada de pollo', 'kg'),
  CatalogItem('Agrosuper', 'Embutidos', 'Salchichas (5 unidades)', 'unidad'),
  CatalogItem('Agrosuper', 'Embutidos', 'Salchichas (1 kg)', 'kg'),
  CatalogItem('San Jorge', 'Fiambres', 'Jamón planchado cerdo', 'kg'),
  CatalogItem('San Jorge', 'Fiambres', 'Jamón pollo', 'kg'),
  CatalogItem('San Jorge', 'Embutidos', 'Mortadela cerdo fina', 'kg'),
  CatalogItem('San Jorge', 'Embutidos', 'Jamonada de cerdo', 'kg'),
  CatalogItem('San Jorge', 'Embutidos', 'Salchichón cerveza', 'kg'),
  CatalogItem('San Jorge', 'Embutidos', 'Salchichón La Preferida', 'kg'),
  CatalogItem('San Jorge', 'Embutidos', 'Salame', 'kg'),
  CatalogItem('Quesos y lácteos', 'Quesos', 'Queso Los Tilos', 'kg'),
  CatalogItem('Quesos y lácteos', 'Quesos', 'Queso gauda', 'kg'),
  CatalogItem('Quesos y lácteos', 'Quesos', 'Queso mantecoso', 'kg'),
  CatalogItem('Quesos y lácteos', 'Quesos', 'Río Cruces de Valdivia', 'kg'),
  CatalogItem('Quesos y lácteos', 'Quesos', 'Sucedáneo', 'kg'),
  CatalogItem('Quesos y lácteos', 'Quesos', 'Queso llanero', 'kg'),
  CatalogItem('Quesos y lácteos', 'Otros', 'Mantequilla', 'kg'),
  CatalogItem('La Reina', 'Embutidos', 'Longaniza', 'kg'),
  CatalogItem('La Reina', 'Fiambres', 'Copa italiana con ají', 'kg'),
  CatalogItem('La Reina', 'Fiambres', 'Copa italiana sin ají', 'kg'),
  CatalogItem('La Reina', 'Fiambres', 'Arrollado de Lomo con ají', 'kg'),
  CatalogItem('La Reina', 'Fiambres', 'Arrollado de Lomo sin ají', 'kg'),
  CatalogItem('La Reina', 'Fiambres', 'Queso cabeza', 'kg'),
  CatalogItem('La Reina', 'Fiambres', 'Arrollado huaso', 'kg'),
];

String catalogKey(String value) => value.trim().toLowerCase()
    .replaceAll('á', 'a').replaceAll('é', 'e').replaceAll('í', 'i')
    .replaceAll('ó', 'o').replaceAll('ú', 'u').replaceAll('ü', 'u')
    .replaceAll(RegExp(r'\s+'), ' ');
