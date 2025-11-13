//
//  GerenteDasAnteriores.swift
//  Gemini
//
//  Created by Turma02-14 on 04/11/25.
//

import Foundation

class GerenteDasAnteriores: ObservableObject {
    @Published var itens: [RespostasPerguntas] = []
    
    func adicionarPerguntaEResposta(_ perguntae: RespostasPerguntas) {
        itens.append(perguntae)
    }
}
