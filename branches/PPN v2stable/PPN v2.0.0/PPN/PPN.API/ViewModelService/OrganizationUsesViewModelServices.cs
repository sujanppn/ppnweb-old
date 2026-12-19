using PPN.Service.Organization;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace PPN.API.ViewModelService
{
    public interface IOrganizationUsesViewModelServices
    {
    }

    public class OrganizationUsesViewModelServices : IOrganizationUsesViewModelServices
    {
        private readonly IOrganizationUsesServices _organizationUsesServices;
        public OrganizationUsesViewModelServices(IOrganizationUsesServices organizationUsesServices)
        {
            _organizationUsesServices = organizationUsesServices;
        }
    }
}