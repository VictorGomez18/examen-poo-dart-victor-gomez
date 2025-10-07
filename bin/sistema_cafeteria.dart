import 'dart:async';
import 'dart:math';

abstract class Preparable {
  Future<void> preparar();
}

abstract class Imprimible {
  String descripcion();
}

enum Size { small, medium, large }

String obtenerNombre(Size size) {
  switch (size) {
    case Size.small:
      return "Pequeño";
    case Size.medium:
      return "Mediano";
    case Size.large:
      return "Grande";
  }
}

abstract class Bebida implements Preparable, Imprimible {
  String id;
  String nombre;
  Size size;
  double precioBase;
  int tiempoBase;

  Bebida(this.id, this.nombre, this.size, this.precioBase, this.tiempoBase);

  double get precioFinal {
    switch (size) {
      case Size.small:
        return precioBase;
      case Size.medium:
        return precioBase + 0.5;
      case Size.large:
        return precioBase + 1.0;
    }
  }

  int get tiempoPreparacion {
    switch (size) {
      case Size.small:
        return tiempoBase;
      case Size.medium:
        return tiempoBase + 1;
      case Size.large:
        return tiempoBase + 2;
    }
  }

  @override
  String descripcion() {
    return '$nombre (${obtenerNombre(size)}) - \$${precioFinal.toStringAsFixed(2)}';
  }

  void servir() {
    print('$nombre ${obtenerNombre(size)} servida al cliente');
  }
}

class Cafe extends Bebida {
  Cafe(String id, Size size) : super(id, "Café Americano", size, 2.5, 3);

  @override
  Future<void> preparar() async {
    print('[${obtenerNombre(size)}] Preparando $nombre...');
    await Future.delayed(Duration(seconds: tiempoPreparacion));
    print('$nombre ${obtenerNombre(size)} listo');
  }
}

class Te extends Bebida {
  Te(String id, Size size) : super(id, "Té Verde", size, 2.0, 2);

  @override
  Future<void> preparar() async {
    print('[${obtenerNombre(size)}] Preparando $nombre...');
    await Future.delayed(Duration(seconds: tiempoPreparacion));
    print('$nombre ${obtenerNombre(size)} listo');
  }
}

class Jugo extends Bebida {
  Jugo(String id, Size size) : super(id, "Jugo Natural", size, 3.0, 4);

  @override
  Future<void> preparar() async {
    print('[${obtenerNombre(size)}] Preparando $nombre...');
    await Future.delayed(Duration(seconds: tiempoPreparacion));
    print('$nombre ${obtenerNombre(size)} listo');
  }
}

class Chocolate extends Bebida {
  Chocolate(String id, Size size)
      : super(id, "Chocolate Caliente", size, 3.5, 5);

  @override
  Future<void> preparar() async {
    print('[${obtenerNombre(size)}] Preparando $nombre...');
    await Future.delayed(Duration(seconds: tiempoPreparacion));
    print('$nombre ${obtenerNombre(size)} listo');
  }
}

class Pedido {
  static int _contador = 1;
  String idPedido;
  List<Bebida> bebidas = [];

  Pedido() : idPedido = 'PED-${_contador++}';

  void agregarBebida(Bebida bebida) {
    bebidas.add(bebida);
  }

  double calcularTotal() {
    double total = 0;
    for (var bebida in bebidas) {
      total += bebida.precioFinal;
    }
    return total;
  }
  
  Stream<String> procesarPedido() async* {
    print('\nIniciando preparación del pedido $idPedido');
    print('=========================================');

    List<Future<String>> tareas = [];

    for (var bebida in bebidas) {
      tareas.add(bebida.preparar().then((_) {
        bebida.servir();
        return '${bebida.nombre} (${obtenerNombre(bebida.size)}) completada';
      }));
    }

    yield 'Preparando ${bebidas.length} bebidas en paralelo...';
    print('-----------------------------------------');

    await for (var resultado in Stream.fromFutures(tareas)) {
      yield resultado;
    }

    double total = calcularTotal();
    yield '-----------------------------------------';
    yield 'Total a pagar: \$${total.toStringAsFixed(2)}';
    yield 'Pedido $idPedido completado con éxito';
  }
}

Bebida generarBebidaAleatoria(String id, Size size, int tipo) {
  switch (tipo) {
    case 0:
      return Cafe(id, size);
    case 1:
      return Te(id, size);
    case 2:
      return Jugo(id, size);
    case 3:
      return Chocolate(id, size);
    default:
      return Cafe(id, size);
  }
}

void main() async {
  final random = Random();
  final sizes = Size.values;

  print("===== SISTEMA DE CAFETERÍA (CTRL + C para salir) =====\n");

  while (true) {
    var pedido = Pedido();
    int cantidad = random.nextInt(4) + 1;

    for (int i = 0; i < cantidad; i++) {
      int tipo = random.nextInt(4);
      var size = sizes[random.nextInt(sizes.length)];
      pedido.agregarBebida(
        generarBebidaAleatoria('B${random.nextInt(999)}', size, tipo),
      );
    }

    print('Nuevo pedido generado: ${pedido.idPedido}');
    for (var b in pedido.bebidas) {
      print('   - ${b.descripcion()}');
    }

    await for (var estado in pedido.procesarPedido()) {
      print('Estado: $estado');
    }

    await Future.delayed(Duration(seconds: random.nextInt(5) + 2));
    print('\n');
  }
}
