//
//  DTODecodingTests.swift
//  CoffeeNyamTests
//
//  Created by Zaitsev Vladislav on 16.05.2026.
//

import XCTest
@testable import CoffeeNyam

final class DTODecodingTests: XCTestCase {
    func test_menuDTO_decodesBackendShape() throws {
        let json = """
        {
          "Promos": [
            {
              "id": "promo-1",
              "image": "https://cdn.example.com/promo.png"
            }
          ],
          "Categories": [
            {
              "id": "category-1",
              "name": "Coffee",
              "toppings": [
                {
                  "id": "topping-1",
                  "name": "Milk",
                  "price": 20,
                  "imageURL": "https://cdn.example.com/milk.png"
                }
              ]
            }
          ],
          "Items": [
            {
              "id": "item-1",
              "name": "Latte",
              "image": "https://cdn.example.com/latte.png",
              "category": "category-1",
              "price": 250,
              "cooktime": 7,
              "availability": true
            }
          ]
        }
        """

        let dto = try JSONDecoder().decode(MenuDTO.self, from: Data(json.utf8))

        XCTAssertEqual(dto.promos.count, 1)
        XCTAssertEqual(dto.promos.first?.id, "promo-1")
        XCTAssertEqual(dto.promos.first?.image, "https://cdn.example.com/promo.png")

        XCTAssertEqual(dto.categories.count, 1)
        XCTAssertEqual(dto.categories.first?.id, "category-1")
        XCTAssertEqual(dto.categories.first?.name, "Coffee")
        XCTAssertEqual(dto.categories.first?.toppings.first?.id, "topping-1")
        XCTAssertEqual(dto.categories.first?.toppings.first?.name, "Milk")
        XCTAssertEqual(dto.categories.first?.toppings.first?.price, 20)
        XCTAssertEqual(dto.categories.first?.toppings.first?.imageURL, "https://cdn.example.com/milk.png")

        XCTAssertEqual(dto.items.count, 1)
        XCTAssertEqual(dto.items.first?.id, "item-1")
        XCTAssertEqual(dto.items.first?.name, "Latte")
        XCTAssertEqual(dto.items.first?.image, "https://cdn.example.com/latte.png")
        XCTAssertEqual(dto.items.first?.category, "category-1")
        XCTAssertEqual(dto.items.first?.price, 250)
        XCTAssertEqual(dto.items.first?.cookTime, 7)
        XCTAssertEqual(dto.items.first?.availability, true)
    }

    func test_userDTO_decodesOptionalFields() throws {
        let json = """
        {
          "id": "11111111-1111-1111-1111-111111111111",
          "name": null,
          "phone": "7771234567",
          "email": null,
          "myAddress": null,
          "message": "Profile loaded",
          "details": "Optional profile fields are empty"
        }
        """

        let dto = try JSONDecoder().decode(UserDTO.self, from: Data(json.utf8))

        XCTAssertEqual(dto.id, "11111111-1111-1111-1111-111111111111")
        XCTAssertNil(dto.name)
        XCTAssertEqual(dto.phone, "7771234567")
        XCTAssertNil(dto.email)
        XCTAssertNil(dto.myAddress)
        XCTAssertEqual(dto.message, "Profile loaded")
        XCTAssertEqual(dto.details, "Optional profile fields are empty")
    }

    func test_addressDTO_decodesCoordinatesTypoKey() throws {
        let json = """
        {
          "address": "Red Avenue 33",
          "coorditnates": {
            "lat": 43.245,
            "lng": 76.87
          }
        }
        """

        let dto = try JSONDecoder().decode(AddressDTO.self, from: Data(json.utf8))

        XCTAssertEqual(dto.address, "Red Avenue 33")
        XCTAssertEqual(dto.coorditnates.lat, 43.245, accuracy: 0.000_001)
        XCTAssertEqual(dto.coorditnates.lng, 76.87, accuracy: 0.000_001)
    }

    func test_phoneRespone_decodesMessageAndOptionalDetails() throws {
        let json = """
        {
          "message": "SMS code sent",
          "details": null
        }
        """

        let dto = try JSONDecoder().decode(PhoneRespone.self, from: Data(json.utf8))

        XCTAssertEqual(dto.message, "SMS code sent")
        XCTAssertNil(dto.details)
    }

    func test_codeRespone_decodesValidTokenAndErrorFields() throws {
        let json = """
        {
          "valide": true,
          "token": "access-token",
          "message": null,
          "details": "Code accepted"
        }
        """

        let dto = try JSONDecoder().decode(CodeRespone.self, from: Data(json.utf8))

        XCTAssertTrue(dto.valide)
        XCTAssertEqual(dto.token, "access-token")
        XCTAssertNil(dto.message)
        XCTAssertEqual(dto.details, "Code accepted")
    }

    func test_refreshRespone_decodesOptionalTokenAndErrorFields() throws {
        let json = """
        {
          "token": null,
          "message": "Refresh failed",
          "details": "Token expired"
        }
        """

        let dto = try JSONDecoder().decode(RefreshRespone.self, from: Data(json.utf8))

        XCTAssertNil(dto.token)
        XCTAssertEqual(dto.message, "Refresh failed")
        XCTAssertEqual(dto.details, "Token expired")
    }

    func test_tokenDTO_decodesToken() throws {
        let json = """
        {
          "token": "access-token"
        }
        """

        let dto = try JSONDecoder().decode(TokenDTO.self, from: Data(json.utf8))

        XCTAssertEqual(dto.token, "access-token")
    }

    func test_orderDTO_decodesOrderIdAndPaymentURL() throws {
        let json = """
        {
          "id": "order-123",
          "url": "https://pay.example.com/order-123"
        }
        """

        let dto = try JSONDecoder().decode(OrderDTO.self, from: Data(json.utf8))

        XCTAssertEqual(dto.id, "order-123")
        XCTAssertEqual(dto.url, "https://pay.example.com/order-123")
    }

    func test_menuExtentionItemDTO_decodesBackendShape() throws {
        let json = """
        {
          "id": "item-1",
          "name": "Latte",
          "price": 250.5,
          "category_id": "category-1",
          "category_name": "Coffee",
          "image": "https://cdn.example.com/latte.png",
          "imagePlaseholder": null,
          "availability": true,
          "cooktime": 7,
          "description": "Coffee with milk",
          "weight": 320
        }
        """

        let dto = try JSONDecoder().decode(MenuExtentionItemDTO.self, from: Data(json.utf8))

        XCTAssertEqual(dto.id, "item-1")
        XCTAssertEqual(dto.name, "Latte")
        XCTAssertEqual(dto.price, 250.5)
        XCTAssertEqual(dto.category_id, "category-1")
        XCTAssertEqual(dto.category_name, "Coffee")
        XCTAssertEqual(dto.image, "https://cdn.example.com/latte.png")
        XCTAssertNil(dto.imagePlaseholder)
        XCTAssertTrue(dto.availability)
        XCTAssertEqual(dto.cooktime, 7)
        XCTAssertEqual(dto.description, "Coffee with milk")
        XCTAssertEqual(dto.weight, 320)
    }

    func test_paymentSocketResponse_decodesStatusAndComputedState() throws {
        let json = """
        {
          "status": "paid"
        }
        """

        let dto = try JSONDecoder().decode(PaymentSocketResponse.self, from: Data(json.utf8))

        XCTAssertEqual(dto.status, "paid")
        XCTAssertTrue(dto.isSuccess)
        XCTAssertFalse(dto.isFailure)
    }

    func test_orderStatusSocketResponse_decodesStatus() throws {
        let json = """
        {
          "status": "DONE"
        }
        """

        let dto = try JSONDecoder().decode(OrderStatusSocketResponse.self, from: Data(json.utf8))

        XCTAssertEqual(dto.status, .done)
        XCTAssertTrue(dto.status.isFinal)
    }

    func test_orderSocketStatus_decodesAllBackendValues() throws {
        let cases: [(raw: String, expected: OrderSocketStatus, isFinal: Bool)] = [
            ("CREATING", .creating, false),
            ("CREATED", .created, false),
            ("COOKING", .cooking, false),
            ("WAITING", .waiting, false),
            ("DONE", .done, true),
            ("CANCEL", .cancel, true)
        ]

        for testCase in cases {
            let json = "\"\(testCase.raw)\""

            let status = try JSONDecoder().decode(OrderSocketStatus.self, from: Data(json.utf8))

            XCTAssertEqual(status, testCase.expected)
            XCTAssertEqual(status.isFinal, testCase.isFinal)
        }
    }

    func test_userDeleteResponse_decodesEmptyBackendBody() throws {
        let json = """
        {}
        """

        XCTAssertNoThrow(try JSONDecoder().decode(UserDeleteResponse.self, from: Data(json.utf8)))
    }
}
