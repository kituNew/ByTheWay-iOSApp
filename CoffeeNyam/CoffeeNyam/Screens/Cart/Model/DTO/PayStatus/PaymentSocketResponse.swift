//
//  PaymentSocketResponse.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 11.05.2026.
//

import Foundation

struct PaymentSocketResponse: ResponseDTO {
    let status: String
    
    var isSuccess: Bool {
        let normalizedStatus = status.lowercased()
        
        return normalizedStatus == "success"
            || normalizedStatus == "succeeded"
            || normalizedStatus == "paid"
            || normalizedStatus == "completed"
    }
    
    var isFailure: Bool {
        let normalizedStatus = status.lowercased()
        
        return normalizedStatus == "failure"
            || normalizedStatus == "failed"
            || normalizedStatus == "cancelled"
            || normalizedStatus == "canceled"
            || normalizedStatus == "rejected"
            || normalizedStatus == "error"
    }
}
