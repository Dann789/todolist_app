class TugasModel {
  int? id;
  String? judul, deskripsi, tanggalJatuhTempo, kategori, createdAt, updatedAt;
  bool? status;

  TugasModel({
    this.id,
    this.judul,
    this.deskripsi,
    this.tanggalJatuhTempo,
    this.kategori,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory TugasModel.fromMap(Map<String, dynamic> map) {
    return TugasModel(
      id: map['id'],
      judul: map['judul'],
      deskripsi: map['deskripsi'],
      tanggalJatuhTempo: map['tanggal_jatuh_tempo'],
      kategori: map['kategori'],
      status: map['status'] == 1,
      createdAt: map['created_at'],
      updatedAt: map['updated_at'],
    );
  }
}