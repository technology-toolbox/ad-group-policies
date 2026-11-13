# Active Directory group policies for Technology Toolbox

Technology Toolbox currently manages four Active Directory forests/domains:

![Active Directory forests](https://assets.techtoolbox.us/blog/jjameson/Images/Infrastructure/Active-Directory-forests-750x175.png)

| Forest/Domain | NetBIOS Domain Name | Created | DFL |
| --- | --- | --- | --- |
| corp.technologytoolbox.com | TECHTOOLBOX | 2006-08-16T00:19:13-07:00 | Windows 2012 |
| corp.fabrikam.com | FABRIKAM | 2013-05-09T11:32:17-06:00 | Windows 2008 R2 |
| extranet.technologytoolbox.com | EXTRANET | 2013-10-13T01:57:52-06:00 | Windows 2008 R2 |
| corp.contoso.com | CONTOSO | 2016-12-06T02:42:05-07:00 | Windows 2012 R2 |

![Active Directory forest creation timeline](https://assets.techtoolbox.us/blog/jjameson/Images/Infrastructure/Active-Directory-forest-creation-timeline-1200x400.png)

> **Note:**
>
> For Technology Toolbox, each forest only contains a single domain.
>
> It's not always the case there is a 1:1 ratio between AD forests and domains, but so far, there has never been a need to create additional domains in a forest. Domains within a single forest inherently have a two-way transitive trust relationship.

## TECHTOOLBOX

This is the original domain for Technology Toolbox. It is used for all internal services and is treated as the most important from a stability perspective (i.e. ideally, no downtime…ever) and most sensitive from a security perspective.

## FABRIKAM

This is a test domain primarily used for evaluating/validating various solutions used by Technology Toolbox (e.g. SharePoint, websites, SQL databases, etc.).

It has limited access to EXTRANET resources.

## EXTRANET

This domain is used for external services provided by Technology Toolbox. For example, partners have credentials in the EXTRANET domain in order to access portals via the Internet.

It has a one-way non-transitive trust relationship with the TECHTOOLBOX domain. In other words, domain users in TECHTOOLBOX can use their credentials to access EXTRANET resources, but not the other way around (i.e. EXTRANET users cannot be granted access to any resources in the TECHTOOLBOX domain).

It also has a one-way non-transitive trust relationship with the FABRIKAM domain. In other words, domain users in FABRIKAM can use their credentials to access EXTRANET resources, but not the other way around.

## CONTOSO

This is a completely standalone test domain. It was initially created to test Active Directory Federation Services, but has since been used as the first place to evaluate any changes to Active Directory (e.g. new group policies).
