module SendMessage::RoleBasedAccessControl {
    use aptos_framework::signer;
    use std::vector;
    use std::error;

    
    const E_NOT_AUTHORIZED: u64 = 1;
    const E_ROLE_NOT_FOUND: u64 = 2;
    const E_ALREADY_HAS_ROLE: u64 = 3;

    
    const ADMIN_ROLE: u8 = 3;
    const MANAGER_ROLE: u8 = 2;
    const USER_ROLE: u8 = 1;

    
    struct UserRoles has store, key {
        roles: vector<u8>, 
        permissions: vector<u8>, 
    }

   
    struct AccessControlSystem has store, key {
        admin_address: address,  
        total_users: u64,      
    }

    public fun initialize_system(admin: &signer) {
        let admin_address = signer::address_of(admin);
        
        
        let system = AccessControlSystem {
            admin_address,
            total_users: 1,
        };
        move_to(admin, system);

       
        let admin_roles = UserRoles {
            roles: vector[ADMIN_ROLE],
            permissions: vector[ADMIN_ROLE],
        };
        move_to(admin, admin_roles);
    }

   
    public fun assign_role(admin: &signer, target_user: &signer, role: u8) 
        acquires UserRoles, AccessControlSystem {
        let admin_address = signer::address_of(admin);
        let target_address = signer::address_of(target_user);
        
        
        let admin_roles = borrow_global<UserRoles>(admin_address);
        assert!(vector::contains(&admin_roles.roles, &ADMIN_ROLE), error::permission_denied(E_NOT_AUTHORIZED));
        
       
        let system = borrow_global_mut<AccessControlSystem>(admin_address);
        
       
        if (!exists<UserRoles>(target_address)) {
            let new_roles = vector[role];
            let new_permissions = get_inherited_permissions(role);
            
            let user_roles = UserRoles {
                roles: new_roles,
                permissions: new_permissions,
            };
            move_to(target_user, user_roles);
            system.total_users = system.total_users + 1;
        } else {
            let user_roles = borrow_global_mut<UserRoles>(target_address);
            assert!(!vector::contains(&user_roles.roles, &role), error::already_exists(E_ALREADY_HAS_ROLE));
            
            vector::push_back(&mut user_roles.roles, role);
            let inherited_perms = get_inherited_permissions(role);
            vector::append(&mut user_roles.permissions, inherited_perms);
        };
    }

   
    fun get_inherited_permissions(role: u8): vector<u8> {
        if (role == ADMIN_ROLE) {
            vector[ADMIN_ROLE, MANAGER_ROLE, USER_ROLE]
        } else if (role == MANAGER_ROLE) {
            vector[MANAGER_ROLE, USER_ROLE]
        } else {
            vector[USER_ROLE]
        }
    }

}
