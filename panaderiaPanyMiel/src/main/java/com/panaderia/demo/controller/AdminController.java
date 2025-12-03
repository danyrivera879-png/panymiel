package com.panaderia.demo.controller;

import com.panaderia.demo.model.Administrador;
import com.panaderia.demo.model.Pedido;
import com.panaderia.demo.model.Producto;
import com.panaderia.demo.model.CategoriaProducto;
import com.panaderia.demo.service.*;
import jakarta.servlet.http.HttpSession;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.math.BigDecimal;

@Controller
@RequestMapping("/admin")
public class AdminController {

    @Autowired
    private ProductoService productoService;

    @Autowired
    private CategoriaService categoriaService;

    @Autowired
    private PedidoService pedidoService;

    @Autowired
    private VentaService ventaService;

    @Autowired
    private MetricasService metricasService;

    // ============================================
    // DASHBOARD PRINCIPAL
    // ============================================
    @GetMapping("/dashboard")
    public String dashboard(HttpSession session, Model model, RedirectAttributes redirect) {
        // Verificar que sea admin
        if (session.getAttribute("adminLogueado") == null) {
            redirect.addFlashAttribute("error", "Debes iniciar sesión como administrador");
            return "redirect:/login";
        }

        Administrador admin = (Administrador) session.getAttribute("adminLogueado");
        model.addAttribute("admin", admin);

        // Estadísticas
        model.addAttribute("totalProductos", productoService.listarTodos().size());
        model.addAttribute("totalPedidos", pedidoService.listarTodos().size());
        model.addAttribute("pedidosPendientes", pedidoService.listarPorEstado(Pedido.EstadoPedido.PENDIENTE).size());
        model.addAttribute("totalVentas", ventaService.listarTodas().size());

        return "admin/dashboard";
    }

    // ============================================
    // GESTIÓN DE PRODUCTOS
    // ============================================
    @GetMapping("/productos")
    public String gestionProductos(HttpSession session, Model model, RedirectAttributes redirect) {
        if (session.getAttribute("adminLogueado") == null) {
            redirect.addFlashAttribute("error", "Acceso denegado");
            return "redirect:/login";
        }

        model.addAttribute("productos", productoService.listarTodos());
        model.addAttribute("categorias", categoriaService.listarActivas());
        return "admin/modificar";
    }

    // Crear producto
    @PostMapping("/productos/crear")
    public String crearProducto(@RequestParam String nombre,
                                @RequestParam Integer idCategoria,
                                @RequestParam BigDecimal precio,
                                @RequestParam Integer stock,
                                @RequestParam(required = false) String descripcion,
                                @RequestParam String imagenUrl,
                                @RequestParam Producto.EstadoProducto estado,
                                RedirectAttributes redirect) {
        try {
            Producto producto = new Producto();
            producto.setNombre(nombre);
            producto.setPrecio(precio);
            producto.setStock(stock);
            producto.setDescripcion(descripcion);
            producto.setImagenUrl(imagenUrl);
            producto.setEstado(estado);

            CategoriaProducto categoria = categoriaService.buscarPorId(idCategoria).orElse(null);
            producto.setCategoria(categoria);

            productoService.guardar(producto);

            System.out.println("✅ Producto creado: " + nombre + " | Precio: S/ " + precio + " | Stock: " + stock);

            redirect.addFlashAttribute("mensaje", "✅ Producto creado exitosamente");
            return "redirect:/admin/productos";

        } catch (Exception e) {
            System.err.println("❌ Error al crear producto: " + e.getMessage());
            redirect.addFlashAttribute("error", "Error al crear producto: " + e.getMessage());
            return "redirect:/admin/productos";
        }
    }

    // Obtener producto por ID (para AJAX)
    @GetMapping("/productos/{id}")
    @ResponseBody
    public ResponseEntity<Producto> obtenerProducto(@PathVariable Integer id) {
        return productoService.buscarPorId(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    // Modificar producto
    @PostMapping("/productos/modificar")
    public String modificarProducto(@RequestParam Integer idProducto,
                                    @RequestParam String nombre,
                                    @RequestParam Integer idCategoria,
                                    @RequestParam BigDecimal precio,
                                    @RequestParam Integer stock,
                                    @RequestParam(required = false) String descripcion,
                                    @RequestParam(required = false) String imagenUrl,
                                    @RequestParam Producto.EstadoProducto estado,
                                    RedirectAttributes redirect) {
        try {
            Producto producto = productoService.buscarPorId(idProducto)
                    .orElseThrow(() -> new RuntimeException("Producto no encontrado"));

            producto.setNombre(nombre);
            producto.setPrecio(precio);
            producto.setStock(stock);
            producto.setDescripcion(descripcion);
            producto.setEstado(estado);

            // Solo actualizar imagen si se proporciona una nueva
            if (imagenUrl != null && !imagenUrl.trim().isEmpty()) {
                producto.setImagenUrl(imagenUrl);
            }

            CategoriaProducto categoria = categoriaService.buscarPorId(idCategoria).orElse(null);
            producto.setCategoria(categoria);

            productoService.guardar(producto);

            System.out.println("✏️ Producto modificado: " + nombre + " | ID: " + idProducto);

            redirect.addFlashAttribute("mensaje", "✅ Producto modificado exitosamente");
            return "redirect:/admin/productos";

        } catch (Exception e) {
            System.err.println("❌ Error al modificar producto: " + e.getMessage());
            redirect.addFlashAttribute("error", "Error al modificar producto: " + e.getMessage());
            return "redirect:/admin/productos";
        }
    }

    // Eliminar producto
    @DeleteMapping("/productos/eliminar/{id}")
    @ResponseBody
    public ResponseEntity<Void> eliminarProducto(@PathVariable Integer id) {
        try {
            productoService.eliminar(id);
            System.out.println("🗑️ Producto eliminado - ID: " + id);
            return ResponseEntity.ok().build();
        } catch (Exception e) {
            System.err.println("❌ Error al eliminar producto: " + e.getMessage());
            return ResponseEntity.badRequest().build();
        }
    }

    // ============================================
    // GESTIÓN DE PEDIDOS
    // ============================================
    @GetMapping("/pedidos")
    public String gestionPedidos(HttpSession session, Model model, RedirectAttributes redirect) {
        if (session.getAttribute("adminLogueado") == null) {
            redirect.addFlashAttribute("error", "Acceso denegado");
            return "redirect:/login";
        }

        model.addAttribute("pedidos", pedidoService.listarTodos());
        return "admin/gestion";
    }

    // Cambiar estado de pedido
    @PostMapping("/pedidos/cambiar-estado/{id}")
    @ResponseBody
    public ResponseEntity<Void> cambiarEstadoPedido(@PathVariable Integer id,
                                                    @RequestBody EstadoRequest request) {
        try {
            Pedido.EstadoPedido nuevoEstado = Pedido.EstadoPedido.valueOf(request.getEstado());
            pedidoService.cambiarEstado(id, nuevoEstado);
            return ResponseEntity.ok().build();
        } catch (Exception e) {
            System.err.println("❌ Error al cambiar estado: " + e.getMessage());
            return ResponseEntity.badRequest().build();
        }
    }

    // Cancelar pedido
    @PostMapping("/pedidos/cancelar/{id}")
    @ResponseBody
    public ResponseEntity<Void> cancelarPedido(@PathVariable Integer id) {
        try {
            pedidoService.cancelarPedido(id);
            return ResponseEntity.ok().build();
        } catch (Exception e) {
            System.err.println("❌ Error al cancelar pedido: " + e.getMessage());
            return ResponseEntity.badRequest().build();
        }
    }

    // ============================================
    // MÉTRICAS
    // ============================================
    @GetMapping("/metricas")
    public String metricas(HttpSession session, Model model, RedirectAttributes redirect) {
        if (session.getAttribute("adminLogueado") == null) {
            redirect.addFlashAttribute("error", "Acceso denegado");
            return "redirect:/login";
        }

        System.out.println("📊 Generando métricas...");

        // Métricas principales
        model.addAttribute("ventasTotales", metricasService.obtenerVentasTotales());
        model.addAttribute("pedidosTotales", metricasService.obtenerTotalPedidos());
        model.addAttribute("productosMasVendidos", metricasService.obtenerProductosVendidos());
        model.addAttribute("promedioVenta", metricasService.obtenerPromedioVenta());

        // Datos para gráficos
        model.addAttribute("ventasUltimos7Dias", metricasService.obtenerVentasUltimos7Dias());
        model.addAttribute("topProductos", metricasService.obtenerTopProductos());
        model.addAttribute("ventasPorCategoria", metricasService.obtenerVentasPorCategoria());

        System.out.println("✅ Métricas generadas correctamente");

        return "admin/metricas";
    }

    // Clase auxiliar para recibir JSON
    static class EstadoRequest {
        private String estado;
        public String getEstado() { return estado; }
        public void setEstado(String estado) { this.estado = estado; }
    }
}