//
//  JedaApp.swift
//  Jeda
//
//  Created by Haddad Hannan Siregar S.Kom. on 30/11/26.
//

import SwiftUI

@main
struct JedaApp: App {
    var body: some Scene {
        DocumentGroup { document in
            ContentView(document: document)
        } makeDocument: { configuration, context in
            JedaDocument()
        }
    }
}
