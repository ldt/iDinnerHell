//
//  CloudKitManager.swift
//  FamilyMealPlanner
//
//  Manages all CloudKit operations for syncing data across devices
//

import Foundation
import CloudKit
import Combine

class CloudKitManager: ObservableObject {
    static let shared = CloudKitManager()

    @Published var isSignedInToiCloud = false
    @Published var permissionStatus: CKContainer_Application_PermissionStatus = .initialState
    @Published var error: String?
    @Published var isSyncing = false

    private let container: CKContainer
    private let privateDatabase: CKDatabase
    private let publicDatabase: CKDatabase

    private init() {
        container = CKContainer(identifier: "iCloud.com.familymealplanner.app")
        privateDatabase = container.privateCloudDatabase
        publicDatabase = container.publicCloudDatabase
    }

    // MARK: - Account Status

    func checkAccountStatus() {
        container.accountStatus { [weak self] status, error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.error = error.localizedDescription
                    self?.isSignedInToiCloud = false
                } else {
                    self?.isSignedInToiCloud = (status == .available)
                    if status != .available {
                        self?.error = "iCloud account not available. Please sign in to iCloud."
                    }
                }
            }
        }
    }

    func requestPermission() {
        container.requestApplicationPermission(.userDiscoverability) { [weak self] status, error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.error = error.localizedDescription
                } else {
                    self?.permissionStatus = status
                }
            }
        }
    }

    // MARK: - Family Members

    func saveFamilyMember(_ member: FamilyMember) async throws {
        let record = member.toCloudKitRecord()
        _ = try await privateDatabase.save(record)
    }

    func fetchFamilyMembers() async throws -> [FamilyMember] {
        let query = CKQuery(recordType: "FamilyMember", predicate: NSPredicate(value: true))
        query.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: true)]

        let results = try await privateDatabase.records(matching: query)
        let members = results.matchResults.compactMap { (_, result) -> FamilyMember? in
            guard case .success(let record) = result else { return nil }
            return FamilyMember.fromCloudKitRecord(record)
        }

        return members
    }

    func deleteFamilyMember(_ member: FamilyMember) async throws {
        guard let recordName = member.recordName else { return }
        let recordID = CKRecord.ID(recordName: recordName)
        _ = try await privateDatabase.deleteRecord(withID: recordID)
    }

    // MARK: - Dishes

    func saveDish(_ dish: Dish) async throws {
        let record = dish.toCloudKitRecord()
        _ = try await privateDatabase.save(record)
    }

    func fetchDishes() async throws -> [Dish] {
        let query = CKQuery(recordType: "Dish", predicate: NSPredicate(value: true))
        query.sortDescriptors = [NSSortDescriptor(key: "name", ascending: true)]

        let results = try await privateDatabase.records(matching: query)
        let dishes = results.matchResults.compactMap { (_, result) -> Dish? in
            guard case .success(let record) = result else { return nil }
            return Dish.fromCloudKitRecord(record)
        }

        return dishes
    }

    func deleteDish(_ dish: Dish) async throws {
        guard let recordName = dish.recordName else { return }
        let recordID = CKRecord.ID(recordName: recordName)
        _ = try await privateDatabase.deleteRecord(withID: recordID)
    }

    // MARK: - Preferences

    func savePreferences(_ preferences: FamilyPreferences) async throws {
        let record = preferences.toCloudKitRecord()
        _ = try await privateDatabase.save(record)
    }

    func fetchPreferences() async throws -> FamilyPreferences? {
        let query = CKQuery(recordType: "FamilyPreferences", predicate: NSPredicate(value: true))
        let results = try await privateDatabase.records(matching: query)

        if let firstResult = results.matchResults.first,
           case .success(let record) = firstResult.1 {
            return FamilyPreferences.fromCloudKitRecord(record)
        }

        return nil
    }

    // MARK: - Sync

    func syncAll() async {
        DispatchQueue.main.async {
            self.isSyncing = true
        }

        defer {
            DispatchQueue.main.async {
                self.isSyncing = false
            }
        }

        do {
            // Sync is automatic with CloudKit
            // This method can be used to trigger manual fetches
            _ = try await fetchFamilyMembers()
            _ = try await fetchDishes()
            _ = try await fetchPreferences()
        } catch {
            DispatchQueue.main.async {
                self.error = "Sync failed: \(error.localizedDescription)"
            }
        }
    }
}
