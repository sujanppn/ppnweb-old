using PPN.Service;
using Repository.Pattern.UnitOfWork;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data.Entity;
using System.Linq;
using System.Reflection;
using System.Web;
using PPN.Service.Lookups;
using PPN.Service.User;

namespace PPN.API.ViewModel
{
    public class UserRegistrationService
    {
        private readonly IUserInfoService _userInfoService;
        private readonly IUnitOfWorkAsync _unitOfWorkAsync;
        private readonly IMemberTypeService _memberTypeService;
        private readonly ICountryService _countryService;

        public UserRegistrationService(IUnitOfWorkAsync unitOfWorkAsync,
            IUserInfoService userInfoService, IMemberTypeService memberTypeService, ICountryService countryService)
        {
            _unitOfWorkAsync = unitOfWorkAsync;
            _userInfoService = userInfoService;
            _memberTypeService = memberTypeService;
            _countryService = countryService;
        }

        public string GetUserMemberType(string email)
        {
            //var query = from u in _userInfoService.Where(x => x.UserEmail == email && x.DeletedDate == null) join m in _memberTypeService.Queryable().Where(x => x.IsActive && x.DeletedDate == null)
            return string.Empty;
        }
       
      
      


    }
   


}