# Overview

As we all know, Active directory stores data in the format of objects in the database ntds.dit, these objects represent different resources such as : Users, computers, groups, OrgUnit, GPO and so on. Indeed, the most common objects are users and computers.

Users represent humans and non-humans while computers represent servers and workstations joined to domain. 
Both are used for the authentication, authorization and applying policies. 
It can be difficult to know how many objects you have in your Active directory, that's why I wrote ADObjectView.

# About ADObjectView 

ADObjectView is a PowerShell tool with a graphical interface, you can switch light to dark mode, it's easy to use effortless.
It helps you to know how many objects users, groups, computers, GPOs you have in your domain controller, It's possible to export them in csv format.
The table below demostrate what you'll know.

|              Users          |            Groups              |     Computers        |    GPOs      |    Deleted Objects      |
|-----------------------------|--------------------------------|----------------------|--------------|-------------------------|
| `Total users`               | `Total Groups`                 | `Total Computers`    | `Total GPOs` | `Total Deleted Objects` |
| `Disabled Users`            | `Members of Administrators`    | `Domain Controllers` |
| `Inactive Users`            | `Members of Domain Admins`     | `Disabled Computers` |
| `Dormant Accounts`          | `Members of Enterprise Admins` | `Inactive Computers` |
| `Expired Accounts`          | `Privileged Groups`            |
| `Locked Accounts`           | `Empty Groups`                 |
| `Account with Admincount 1` |
| `Account with sIDHistory`   |
| `Account with SPNs`         |

# How to use it

It's simple, just download the script for the security reason, it can be blocked.
To unblock the script using the PowerShell command : unblock-file ADViewObject.ps1
after that, run the script .\ADObjectView.ps1

# Dark Mode
<img width="1920" height="953" alt="ADObjectView_00" src="https://github.com/user-attachments/assets/d446e6eb-1f63-4099-8fee-262f9fb1785d" />

# Light Mode
<img width="1920" height="956" alt="ADObjectView_01" src="https://github.com/user-attachments/assets/6c86af2d-847d-496d-9b2f-99b8cb686b49" />

# Conlusion

We know that the age of some Domain controller is over ten years and some accounts also have this age with excessive privilege.
Identity lifecycle can only be done when you have a control over it, several identities have permenant privilege that remain unknown until something happens.
ADObjectView helps to track locked, inactive, dormant and privilege accounts, as well as other objects.