import ReproLib
import Testing
import X509

struct ReproTests {
    @Test func direct() { #expect(!Certificate.SerialNumber().description.isEmpty) }
    @Test func throughLibrary() { #expect(!Lib.serial().isEmpty) }
}
