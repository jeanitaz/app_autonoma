import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_database/ui/firebase_animated_list.dart';

class Vistatotal extends StatelessWidget {
  const Vistatotal({super.key});

  @override
  Widget build(BuildContext context) {
    final String uid = FirebaseAuth.instance.currentUser!.uid;
    final Query dbRef = FirebaseDatabase.instance.ref("usuarios/$uid/gastos");

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Historial de Gastos",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.cyan.shade800,
        elevation: 4,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: FirebaseAnimatedList(
          query: dbRef,
          itemBuilder: (context, snapshot, animation, index) {
            Map item = snapshot.value as Map;
            item['key'] = snapshot.key;

            return SizeTransition(
              sizeFactor: animation,
              child: Card(
                elevation: 3,
                shadowColor: Colors.cyan.withOpacity(0.2),
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.cyan.shade50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.attach_money, color: Colors.cyan.shade800),
                  ),
                  onTap: () => mostrarDetalles(context, item),
                  title: Text(
                    "${item['titulo']}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.cyan.shade900,
                    ),
                  ),
                  subtitle: Text(
                    "\$ ${item['precio']}",
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit_rounded, color: Colors.cyan.shade600),
                        onPressed: () => mostrarFormularioEdicion(context, item),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete_outline_rounded, color: Colors.red.shade400),
                        onPressed: () => eliminarGasto(item['key']),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void eliminarGasto(String key) {
    final String uid = FirebaseAuth.instance.currentUser!.uid;
    FirebaseDatabase.instance.ref("usuarios/$uid/gastos/$key").remove();
  }

  void mostrarDetalles(BuildContext context, Map gasto) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      backgroundColor: Colors.white,
      builder: (context) => Container(
        padding: const EdgeInsets.all(30),
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "Detalle del Gasto",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.cyan.shade900,
              ),
            ),
            const Divider(height: 30),
            _buildDetailRow(Icons.label, "Título", "${gasto['titulo']}"),
            const SizedBox(height: 15),
            _buildDetailRow(Icons.monetization_on, "Precio", "\$ ${gasto['precio']}"),
            const SizedBox(height: 15),
            _buildDetailRow(Icons.description, "Descripción", "${gasto['descripcion']}"),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.cyan.shade700),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text("Cerrar", style: TextStyle(color: Colors.cyan.shade800)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.cyan.shade700, size: 20),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
            Text(value, style: TextStyle(fontSize: 16, color: Colors.grey.shade800, fontWeight: FontWeight.w500)),
          ],
        ),
      ],
    );
  }

  void mostrarFormularioEdicion(BuildContext context, Map gasto) {
    final tituloController = TextEditingController(text: gasto['titulo']);
    final precioController = TextEditingController(text: gasto['precio']);
    final descController = TextEditingController(text: gasto['descripcion']);

    final inputDecoration = InputDecoration(
      filled: true,
      fillColor: Colors.grey.shade100,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      labelStyle: TextStyle(color: Colors.cyan.shade800),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Editar Gasto", style: TextStyle(color: Colors.cyan.shade900, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: tituloController,
              decoration: inputDecoration.copyWith(labelText: "Título", prefixIcon: const Icon(Icons.label_outline)),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: precioController,
              keyboardType: TextInputType.number,
              decoration: inputDecoration.copyWith(labelText: "Precio", prefixIcon: const Icon(Icons.attach_money)),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descController,
              decoration: inputDecoration.copyWith(labelText: "Descripción", prefixIcon: const Icon(Icons.description_outlined)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar", style: TextStyle(color: Colors.grey)),
          ),
          FilledButton(
            onPressed: () {
              actualizarGasto(gasto['key'], tituloController.text, precioController.text, descController.text);
              Navigator.pop(context);
            },
            style: FilledButton.styleFrom(
              backgroundColor: Colors.cyan.shade700,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text("Actualizar"),
          ),
        ],
      ),
    );
  }

  void actualizarGasto(String key, String t, String p, String d) {
    final String uid = FirebaseAuth.instance.currentUser!.uid;
    FirebaseDatabase.instance.ref("usuarios/$uid/gastos/$key").update({
      "titulo": t,
      "precio": p,
      "descripcion": d,
    });
  }
}