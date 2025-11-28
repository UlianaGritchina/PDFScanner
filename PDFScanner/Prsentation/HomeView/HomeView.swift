//
//  ContentView.swift
//  PDFScanner
//
//  Created by Ульяна Гритчина on 24.11.2025.
//

import SwiftUI
import VisionKit

struct HomeView: View {
    
    // MARK: StateObject
    
    @StateObject private var viewModel = ViewModel()
    
    // MARK: State
    
    @State private var isOpenPDFViewer = false
    @State private var document: Document?
    
    init() {
        UINavigationBar.appearance().titleTextAttributes = [.foregroundColor: UIColor.accent]
        UINavigationBar.appearance().largeTitleTextAttributes = [.foregroundColor: UIColor.accent]
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.background.ignoresSafeArea()
                if viewModel.isShowingDocuments {
                    ScrollView {
                        documentsList
                    }
                } else {
                    if viewModel.isFetchingDocuments {
                        ProgressView()
                    } else {
                        emptyStateView
                    }
                }
            }
            .navigationTitle(viewModel.savedDocuments?.isEmpty ?? true ? "" : "My Documents")
            .overlay(alignment: .bottom) { scanButton }
            .fullScreenCover(isPresented: $viewModel.isOpenDocumentDetailView, onDismiss: {
                viewModel.fetchSavedDocuments()
            }, content: {
                if let selectedDocument = viewModel.selectedDocument {
                    DocumentDetailView(document: selectedDocument)
                }
            })
            .fullScreenCover(isPresented: $viewModel.isOpenScannerView) {
                PDFScannerView() { scan in
                    viewModel.openNewFileView(scan: scan)
                }
            }
            .fullScreenCover(isPresented: $viewModel.isOpenPaywall, content: {
                NavigationView {
                    PaywallView()
                        .toolbar {
                            ToolbarItem(placement: .topBarLeading) {
                                Button(action: { viewModel.isOpenPaywall = false }) {
                                    Image(systemName: "xmark")
                                }
                            }
                        }
                }
            })
            .sheet(isPresented: $viewModel.isOpenNewFileView,
                   onDismiss: {
                viewModel.fetchSavedDocuments(newFileViewDismissed: true)
            }, content: {
                if let scan = viewModel.scan {
                    NewFileView(scan: scan)
                }
            })
            .sheet(isPresented: $viewModel.isOpenActivityView) {
                if let url = viewModel.shareURL {
                    ActivityView(activityItems: [url])
                }
            }
        }
    }
}

#Preview {
    HomeView()
}

extension HomeView {
    
    private var scanButton: some View {
        Button(action: { viewModel.openScannerView() }) {
            HStack {
                Image(systemName: "plus")
                    .foregroundStyle(.white)
                    .font(.system(size: 16, weight: .semibold))
            }
            .padding(17)
            .background(Color.accent)
            .clipShape(.circle)
        }
        .padding(.bottom, 20)
    }
    
    private var documentsList: some View {
        VStack(spacing: 16) {
            if let savedDocuments = viewModel.savedDocuments {
                ForEach(savedDocuments) { document in
                    Button(action: { viewModel.openDocumentDetailView(document: document) }) {
                        DocumentRowView(document: document) {
                            viewModel.share(document: document)
                        }
                    }
                }
            }
        }
        .padding()
        .padding(.bottom, 100)
    }
    
    private var emptyStateView: some View {
        VStack {
            Text("Go add your first document")
                .foregroundStyle(.accent)
                .font(.system(size: 36, weight: .bold))
                .multilineTextAlignment(.center)
            
            Text("Just click on the plus sign!")
                .foregroundStyle(Color.accentSecondary)
                .font(.system(size: 16, weight: .bold))
                .padding(.top, 4)
            
            Spacer()
            
            Image("cuate")
                .resizable()
                .frame(width: 266, height: 268)
                .scaledToFit()
            
            Spacer()
        }
        .padding(.top, 50)
    }
    
    struct DocumentRowView: View {
        let document: Document
        let shareDocumentAction: () -> ()
        var body: some View {
            HStack(alignment: .top) {
                if let uiImage = UIImage(data: document.pages?.first?.data ?? Data()) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .frame(width: 93, height: 108)
                        .scaledToFit()
                        .cornerRadius(10)
                }
                
                VStack(alignment: .leading) {
                    Text(document.name)
                        .foregroundStyle(.black)
                        .font(.system(size: 24, weight: .bold))
                        .multilineTextAlignment(.leading)
                    
                    Text(document.formatedDateCreated)
                        .foregroundStyle(.black)
                        .font(.system(size: 16, weight: .semibold))
                    
                    Button(action: { shareDocumentAction() }) {
                        Image("ic_share")
                            .resizable()
                            .frame(width: 16, height: 16)
                            .padding(10)
                            .background(Color.accent)
                            .clipShape(.circle)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .cardBackground()
        }
    }
}
