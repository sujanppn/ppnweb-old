using Elmah;
using PPN.API.Models;
using PPN.API.ViewModel;
using PPN.Entities.Models.User;
using PPN.Service.User;
using Repository.Pattern.UnitOfWork;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Web;

namespace PPN.API.ViewModelService
{
    public interface IGuardianViewModelService
    {
        Task<CommonResponseModel> GetGuardians();
        CommonResponseModel GetGuardians(int userId);
        List<FamilyGuardian> GetGuardians(List<int> userIds);
        List<FamilyGuardian> GetNotifiableGuardians(List<int> userIds);
        //Task<CommonResponseModel> UpdateGuardian(GuardianModel guardian);
        
    }
    public class GuardianViewModelService: IGuardianViewModelService
    {
        private readonly IFamilyInfoService _familyInfoService;
        private readonly IUnitOfWorkAsync _unitOfWorkAsync;
        private readonly CustomUserManager _userManager;

        public GuardianViewModelService(IUnitOfWorkAsync unitOfWorkAsync, IFamilyInfoService familyInfoService)
        {
            _familyInfoService = familyInfoService;
            _unitOfWorkAsync = unitOfWorkAsync;
            _userManager = Startup.UserManagerFactory();
        }
        public async Task<CommonResponseModel> GetGuardians()
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var guardians = _familyInfoService.GetUserGuardians(user.UserId);

            var response = new CommonResponseModel() { IsError = false, Data = guardians.ToList() };
            return response;
        }

        public CommonResponseModel GetGuardians(int userId)
        {
            var guardians = _familyInfoService.GetUserGuardians(userId);
            var response = new CommonResponseModel() { IsError = false, Data = guardians.ToList() };
            return response;
        }

        public List<FamilyGuardian> GetGuardians(List<int> userIds)
        {
            var guardians = _familyInfoService.GetUserGuardians(userIds);

            return guardians.ToList();
        }

        public List<FamilyGuardian> GetNotifiableGuardians(List<int> userIds)
        {
            return _familyInfoService.GetNotificationReceivingUserGuardians(userIds).ToList();
        }

      
    }
}