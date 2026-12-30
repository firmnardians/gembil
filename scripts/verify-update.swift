// Checks a signature against the public key in the app: verify-update.swift <file> <public key> <signature>
import CryptoKit
import Foundation

let arguments = CommandLine.arguments
guard arguments.count == 4,
      let file = try? Data(contentsOf: URL(fileURLWithPath: arguments[1])),
      let key = Data(base64Encoded: arguments[2]), let publicKey = try? Curve25519.Signing.PublicKey(rawRepresentation: key),
      let signature = Data(base64Encoded: arguments[3]), publicKey.isValidSignature(signature, for: file)
else {
    FileHandle.standardError.write(Data("The private key does not match SUPublicEDKey in Info.plist.\n".utf8))
    exit(1)
}
print("The signature matches the public key in the app.")
