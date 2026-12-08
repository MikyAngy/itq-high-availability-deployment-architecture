package com.ecom.inventory;

import io.quarkus.test.junit.QuarkusTest;
import org.junit.jupiter.api.Test;

import static io.restassured.RestAssured.given;
import static org.hamcrest.CoreMatchers.is;

@QuarkusTest
class InventoryResourceTest {
    @Test
    void testInventoryEndpoint() {
        given()
          .when().get("/v1/inventory")
          .then()
             .statusCode(200)
             .body("service", is("inventory-service"))
             .body("status", is("UP"))
             .body("version", is("v1.1.0"));
    }

}
