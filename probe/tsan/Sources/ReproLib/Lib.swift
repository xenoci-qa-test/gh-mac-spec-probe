import X509

public enum Lib {
    public static func serial() -> String { Certificate.SerialNumber().description }
}
