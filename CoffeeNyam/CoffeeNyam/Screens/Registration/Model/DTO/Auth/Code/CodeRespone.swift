//
//  CodeRespone.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 04.04.2026.
//

struct CodeRespone: ResponseDTO {
    let valide: Bool
    let token: String?
    
    let message: String?
    let details: String?
}
