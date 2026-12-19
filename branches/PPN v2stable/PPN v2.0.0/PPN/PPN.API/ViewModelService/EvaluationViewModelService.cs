using System.Collections.Generic;
using System.Threading;
using Microsoft.AspNet.Identity;
using Newtonsoft.Json;
using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.Service.Scheduler;

namespace PPN.API.ViewModelService
{
    public interface IEvaluationViewModelService
    {
        int? GetTryoutIdOfPlayer(int eventMetaId, int userId, int requestingUserId);
        List<object> GetPlayerEvaluationResults(int tryoutId, int requestingUserId);

        CommonResponseModel GetPlayerEvaluationDetail(int tryoutId,int activityGroupId = 0);
        
    }
    public class EvaluationViewModelService : IEvaluationViewModelService
    {
        private readonly CustomUserManager _userManager;
        private readonly ITaskService _taskService;

        public EvaluationViewModelService(ITaskService taskService)
        {
            _userManager = Startup.UserManagerFactory();
            _taskService = taskService;
        }

        public int? GetTryoutIdOfPlayer(int eventMetaId, int userId, int requestingUserId)
        {
            return _taskService.GetTryoutId(eventMetaId, userId, requestingUserId);
        }

        public List<object> GetPlayerEvaluationResults(int tryoutId, int requestingUserId)
        {
            var evaluationList= new List<object>();
            var activityGroups = _taskService.GetPlayerActivityGroups(tryoutId, requestingUserId);

            foreach (var activityGroup in activityGroups)
            {
                var evaluationJson = _taskService.GetPlayerEvaluationJson(tryoutId, activityGroup, requestingUserId, UtilityHelpers.GetAppSettings("ApiURL"));
                if (!string.IsNullOrEmpty(evaluationJson))
                {
                    var jsonObject = JsonConvert.DeserializeObject(evaluationJson);
                    evaluationList.Add(jsonObject);
                }
            }

            return evaluationList;
        }

        public CommonResponseModel GetPlayerEvaluationDetail(int tryoutId, int activityGroupId = 0)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _taskService.GetPlayerEvaluationDetail(tryoutId,user.UserId,activityGroupId);
            var returnmodel = new CommonResponseModel();
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnmodel.Data = data;
            return returnmodel;
        }
    }
}