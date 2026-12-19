import XCTest
@testable import APHEscoteiro

@MainActor
final class NewOccurrenceValidationTests: XCTestCase {
    private func validStepOne() -> OccurrenceForm {
        var form = OccurrenceForm()
        form.participant = MockData.participants[0]
        form.activityID = MockData.acampamentoID
        form.type = .trauma
        form.chiefComplaint = "Corte na mão"
        return form
    }

    func testEmptyFormReportsAllIdentificationFields() {
        let issues = NewOccurrenceInteractor.issues(for: OccurrenceForm(), step: .identification)
        XCTAssertEqual(Set(issues.keys), [.participant, .activity, .type, .chiefComplaint])
    }

    func testCareRequiresProcedureOrIntervention() {
        var form = validStepOne()
        XCTAssertEqual(NewOccurrenceInteractor.issues(for: form, step: .care)[.care], .missing)
        form.interventions = "Compressão local"
        XCTAssertNil(NewOccurrenceInteractor.issues(for: form, step: .care)[.care])
    }

    func testHospitalReferralRequiresDestination() {
        var form = validStepOne()
        form.procedures = ["Curativo"]
        form.referralType = .healthUnit
        XCTAssertEqual(NewOccurrenceInteractor.issues(for: form, step: .care)[.referralDestination], .missing)
        form.referralDestination = "UPA Atibaia"
        XCTAssertTrue(NewOccurrenceInteractor.issues(for: form, step: .care).isEmpty)
    }

    func testVitalSignsOutOfRangeAndNonNumeric() {
        var reading = VitalSignsInput()
        reading.heartRate = "900"
        if case .vitalSignOutOfRange(let name, _)? = VitalSignsRules.issue(for: reading) {
            XCTAssertEqual(name, "FC")
        } else { XCTFail("Esperava FC fora da faixa") }

        reading.heartRate = "9a"
        XCTAssertEqual(VitalSignsRules.issue(for: reading), .vitalSignNotNumeric(name: "FC"))

        reading.heartRate = "88"
        reading.temperature = "37,5"
        XCTAssertNil(VitalSignsRules.issue(for: reading))
    }

    func testMakeBodyConvertsFormAndSkipsEmptyReadings() throws {
        var form = validStepOne()
        form.procedures = ["Curativo"]
        var reading = VitalSignsInput()
        reading.temperature = "37,8"
        reading.oxygenSaturation = "97"
        form.vitalSigns = [reading, VitalSignsInput()]
        form.referralType = .returnToActivity
        form.referralDestination = "não deve ir"

        let body = try XCTUnwrap(NewOccurrenceInteractor.makeBody(from: form))
        XCTAssertEqual(body.participantRegistrationNumber, "1234567")
        XCTAssertEqual(body.vitalSigns.count, 1)
        XCTAssertEqual(body.vitalSigns[0].temperature, 37.8)
        XCTAssertEqual(body.vitalSigns[0].oxygenSaturation, 97)
        XCTAssertNil(body.referral.destination)
        XCTAssertNil(body.interventions)
    }
}

final class APIErrorMappingTests: XCTestCase {
    func testProblemDetailsCodesWinOverStatus() {
        let problem = ProblemDetails(type: nil, title: nil, status: 503, detail: nil, code: "paxtu_unavailable")
        XCTAssertEqual(APIError.from(status: 503, problem: problem), .paxtuUnavailable)
        let unavailable = ProblemDetails(type: nil, title: nil, status: 404, detail: nil, code: "medical_record_unavailable")
        XCTAssertEqual(APIError.from(status: 404, problem: unavailable), .medicalRecordUnavailable)
    }

    func testStatusFallbacks() {
        XCTAssertEqual(APIError.from(status: 403, problem: nil), .forbidden(nil))
        XCTAssertEqual(APIError.from(status: 502, problem: nil), .server)
        XCTAssertEqual(APIError.from(urlError: URLError(.notConnectedToInternet)), .offline)
    }

    func testDecodesDatesWithAndWithoutFractions() throws {
        XCTAssertNotNil(DateParsers.parse("2026-12-19T20:01:00Z"))
        XCTAssertNotNil(DateParsers.parse("2026-12-19T20:01:00.123Z"))
        XCTAssertNotNil(DateParsers.parse("2012-03-14"))
    }
}
