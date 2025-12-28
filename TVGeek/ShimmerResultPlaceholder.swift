//
//  ShimmerResultPlaceholder.swift
//  TVGeek
//
//  Created by Martina Contestabile on 28/12/25.
//
import SwiftUI

struct ShimmerResultPlaceholder: View {
    @State private var phase: CGFloat = -200

    var body: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(Color.gray.opacity(0.3))
            .frame(height: 180)
            .overlay(
                Rectangle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [.clear, .white.opacity(0.4), .clear]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: 80)
                    .offset(x: phase)
                    .onAppear {
                        withAnimation(.linear(duration: 1.2).repeatForever(autoreverses: false)) {
                            phase = 300
                        }
                    }
            )
            .padding(.horizontal)
    }
}
