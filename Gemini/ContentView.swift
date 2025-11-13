//
//  ContentView.swift
//  Gemini
//

import SwiftUI
import GoogleGenerativeAI

struct RespostasPerguntas: Identifiable, Hashable{
    var id : Int
    var resposta : String
    var pergunta : String
}

struct ContentView: View {
    let model = GenerativeModel(name: "gemini-2.5-flash", apiKey: APIKey.default)
    @State var textInput = ""
    @State var aiResponse = "Olá! Como posso lhe ajudar?"
    @State var numeroExecutado : Int = 0
    
    @StateObject var gerenteDasAnteriores = GerenteDasAnteriores()
    
    func sendMessage(){
        let perguntaAtual = textInput
        aiResponse = "Carregando..."
        
        Task {
            do{
                let response = try await model.generateContent(perguntaAtual)
                
                guard let text = response.text else{
                    aiResponse = "Desculpe, não consegui processar isso\nPor favor tente de novo"
                    return
                }
                
                // SALVA A PERGUNTA E RESPOSTA
                let novaPerguntaResposta = RespostasPerguntas(
                    id: gerenteDasAnteriores.itens.count + 1,
                    resposta: text,
                    pergunta: perguntaAtual
                )
                gerenteDasAnteriores.adicionarPerguntaEResposta(novaPerguntaResposta)
                
                DispatchQueue.main.async {
                    textInput = ""
                    aiResponse = text
                }
                
            } catch {
                aiResponse = "Algo deu errado!\n \(error.localizedDescription)"
            }
        }
    }
    
    var body: some View {
        ZStack{
            LinearGradient(
                colors: [Color.orange.opacity(0.1), Color.brown.opacity(0.1)], startPoint: .topLeading, endPoint: .bottomTrailing)
                        .ignoresSafeArea()
            
            VStack {
                //Cabeçalho
                VStack{
                    if numeroExecutado == 0{
                        HStack() {
                            Image(systemName: "hammer.circle.fill")
                                .font(.largeTitle)
                                .foregroundColor(.orange)
                            
                            VStack(alignment: .leading) {
                                Text("C & C")
                                    .font(.title)
                                    .fontWeight(.black)
                                    .foregroundColor(.brown)
                                Text("Cimento & Cifras")
                                    .font(.title3)
                                    .fontWeight(.medium)
                                    .foregroundColor(.orange)
                            }
                        }
                        Text("Uma IA de finanças para trabalhadores autônomos da construção civil.")
                            .multilineTextAlignment(.center)
                            .foregroundColor(.gray)
                            .padding(.horizontal)
                    } else{
                        HStack {
                            Image(systemName: "building.2.crop.circle")
                                .font(.title2)
                                .foregroundColor(.orange)
                            Text("Cimento & Cifras")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(.brown)
                        }
                    }
                }
                .padding(.top)
                //Fim do Cabeçalho
                
                //----------------------------
                
                //Área do histórico de conversas
                ScrollView {
                    VStack {
                        //Histórico de conversas salvas
                        ForEach(gerenteDasAnteriores.itens) { item in
                            VStack {
                                //Pergunta na direita
                                HStack {
                                    Spacer()
                                    Text(item.pergunta)
                                        .padding(12)
                                        .background(Color.orange.opacity(0.9))
                                        .foregroundColor(.white)
                                        .cornerRadius(16)
                                        .padding(.horizontal)
                                }
                                
                                //Resposta na esquerda
                                HStack {
                                    Text(item.resposta)
                                        .padding(12)
                                        .background(Color.white)
                                        .foregroundColor(.black)
                                        .cornerRadius(16)
                                        .shadow(color: .gray.opacity(0.2), radius: 3, x: 0, y: 1)
                                    Spacer()
                                }
                                .padding(.horizontal)
                            }
                        }
                        
                        //Indica que ta carregando a resposta
                        if aiResponse == "Carregando..." {
                            HStack {
                                ProgressView()
                                    .padding(12)
                                    .background(Color.white)
                                    .foregroundColor(.gray)
                                    .cornerRadius(16)
                                    .shadow(color: .gray.opacity(0.2), radius: 3, x: 0, y: 1)
                                Spacer()
                            }
                            .padding(.horizontal)
                        }
                        
                    }
                    //fim do VStack
                }
                
                Spacer()
                
                //Área de input
                VStack{
                    HStack{
                        TextField(text: $textInput){
                            Text("Digite sua pergunta sobre finanças...")
                                .foregroundColor(.gray)
                        }
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .overlay(RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.orange, lineWidth: 1))
                        
                        Button(action:{
                            sendMessage()
                            numeroExecutado += 1
                        },label: {
                            Image(systemName: "arrowshape.up.fill")
                                    .foregroundColor(.white)
                                    .frame(width: 30,height: 40)
                                    .background(Color.orange)
                                    .clipShape(Circle())
                        })

                    }
                    if gerenteDasAnteriores.itens.isEmpty {
                        Text("Ex: Como calcular o custo de uma obra?")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
        }
    }
}

#Preview {
    ContentView()
//        .environmentObject(GerenteDasAnteriores())
    //usar enviromentObject somente quando quiser
}
