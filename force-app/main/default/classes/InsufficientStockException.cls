/**
 * Thrown when an order item asks for more units than the product has in stock (R6).
 * Message format: Insufficient stock for {Product Name}. Available: {n}, Requested: {n}
 */
public class InsufficientStockException extends Exception {

    public static InsufficientStockException create(String productName, Decimal available, Decimal requested) {
        return new InsufficientStockException(
            'Insufficient stock for ' + productName +
            '. Available: ' + plain(available) + ', Requested: ' + plain(requested)
        );
    }

    private static String plain(Decimal value) {
        return value == null ? '0' : value.stripTrailingZeros().toPlainString();
    }
}
