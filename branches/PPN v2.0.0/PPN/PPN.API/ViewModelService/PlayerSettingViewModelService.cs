using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using Microsoft.AspNet.Identity;
using PPN.API.Models;
using PPN.API.ViewModel;
using PPN.Entities.Core;
using PPN.Entities.Models.User;
using PPN.Entities.StoredProcedures.Models.Lookup;
using PPN.Entities.StoredProcedures.Models.User;
using PPN.Service;
using PPN.Service.User;
using Repository.Pattern.UnitOfWork;
using PPN.Service.Measurement;
using PPN.Entities;
using Elmah;

namespace PPN.API.ViewModelService
{
    public interface IPlayerSettingViewModelService
    {
        BhagPaginationViewModel GetBhagViewModelList(int userId, int pageIndex, int pageSize, string direction, string field, string seartchText);
        void SaveBhag(BhagViewModel model);
        void DeleteBhag(int bhagId, int userid);
        void SaveBhagMilestones(BhagMilestoneViewModel model);
        void DeleteBhagMilestone(int bhagId, int bhagMilestoneId);
        List<BhagMilestoneViewModel> GetBhagMilestone(int userId, int bhagId);

        BioMeasurementPaginationViewModelFormatted GetBiometricInformationList(int userId, int pageIndex, int pageSize, string direction, string field, string seartchText);
        void DeleteBiometricInformation(int bioMeasurementId, int userid);
        void SaveBiometricInformation(BioMeasurementViewModel model, bool updateUserProfile);
        BioMeasurementViewModel GetCurrentBiometric(int userId);
        List<BioMeasurementViewModel> GetMesurementListFilterBiometriAttribute(int userId, int bioCategoryId, int year, int month);
        List<SelectModelLookupName> GetUnifromLookUp(int sportsId);
        List<UserUniformModel> GetUserUniform(int sportsId, int userId = 0, int playerId = 0);
        BhagViewModel GetBhagRecord(int userid);

        void SavePlayerUniformData(List<UserUniformMeasurement> lstOfUniformData, int userId, int? sportsId, string jerseyNumber);

        CommonResponseModel SaveGoal(GoalViewModel model);

        CommonResponseModel GoalDelete(int id);

        GoalDetailModel GetGoalDetails(int id);

        GoalPagination GetGoals(GoalPaginationInputModel model, int? userId = 0);

        CommonResponseModel SaveGoalMeasurement(GoalMeasurementViewModel model);

        CommonResponseModel GoalMeasurementDelete(int id);

        GoalDetailModel GetGoalMeasurementDetails(int id);

        GoalMeasurementPagination GetGoalMeasurements(GoalMeasurementPaginationInputModel searchModel);
        List<SelectModelLookupName> GetBioCatagoryList();

        CommonResponseModel GetBiometricsKpm(int kpmCategoryId, int userId, int kpmYear);


    }

    public class PlayerSettingViewModelService : IPlayerSettingViewModelService
    {
        private readonly IBhagService _bhagService;
        private readonly IUnitOfWorkAsync _unitOfWorkAsync;
        private readonly IUniformServices _uniformServices;
        private readonly IPlayerUniformMeasurementServices _playerUniformMeasurementServices;
        private readonly IBhagMilestoneService _bhagMilestoneService;
        private readonly CustomUserManager _userManager;
        private readonly IGoalService _goalService;
        private readonly IBioCategoryService _bioCatagoryService;
        private readonly IBioMeasurementService _bioMeasurementService;
        private readonly IBioMeasurementDetailsService _bioMeasurementDetailsService;
        private readonly IUserProfileService _userProfileService;
        private readonly IPlayerDraftService _playerDraftService;


        public PlayerSettingViewModelService(IUnitOfWorkAsync unitOfWorkAsync, IBhagService bhagService,
            IUniformServices uniformServices,
            IPlayerUniformMeasurementServices playerUniformMeasurementServices, IBhagMilestoneService bhagMilestoneService,
            IGoalService goalService,
            IBioMeasurementService bioMeasurementService,
            IBioMeasurementDetailsService bioMeasurementDetailsService, IPlayerDraftService playerDraftService,
            IBioCategoryService bioCatagoryService, IUserProfileService userProfileService)
        {
            _unitOfWorkAsync = unitOfWorkAsync;
            _bhagService = bhagService;
            _uniformServices = uniformServices;
            _playerUniformMeasurementServices = playerUniformMeasurementServices;
            _bhagMilestoneService = bhagMilestoneService;
            _userManager = Startup.UserManagerFactory();
            _goalService = goalService;
            _bioCatagoryService = bioCatagoryService;
            _bioMeasurementService = bioMeasurementService;
            _bioMeasurementDetailsService = bioMeasurementDetailsService;
            _playerDraftService = playerDraftService;
            _userProfileService = userProfileService;
        }
        public BhagPaginationViewModel GetBhagViewModelList(int userId, int pageIndex, int pageSize, string direction, string field, string seartchText)
        {

            var query = _bhagService.Query(x => x.DeletedDate == null && x.UserId == userId).Select(x => new BhagViewModel
            {
                BhagId = x.BhagId,
                BhagName = x.BhagName,
                UserId = x.UserId,
                CompletionYearTarget = x.CompletionYearTarget,
                Status = x.Status
            });

            if (direction != "" && field != "")
            {
                if (direction == "asc")
                {
                    query = query.OrderBy(x => x.GetType().GetProperty(field).GetValue(x, null));
                }
                else
                {
                    query = query.OrderByDescending(x => x.GetType().GetProperty(field).GetValue(x, null));
                }
            }
            var result = new PagedList<BhagViewModel>(query.ToList(), pageIndex - 1, pageSize);
            var model = new BhagPaginationViewModel { Bhag = result.ToList() };

            var pagination = new Pagination
            {
                PageNumber = result.PageIndex,
                PageSize = result.PageSize,
                TotalRecords = result.TotalCount
            };
            model.Pagination = pagination;

            return model;
        }
        public void SaveBhag(BhagViewModel model)
        {
            var entityModel = new Bhag
            {
                BhagId = model.BhagId,
                BhagName = model.BhagName,
                CompletionYearTarget = model.CompletionYearTarget,
                Status = model.Status,
                UserId = model.UserId ?? 0,
                CreatedDate = DateTime.UtcNow,
                CreatedBy = model.RequestingUserId ?? 0
            };
            var bhagRecord = _bhagService.Query(x => x.UserId == model.UserId && x.DeletedDate == null).Select(x => x.BhagId).FirstOrDefault();
            if (bhagRecord > 0)
            {
                entityModel.BhagId = bhagRecord;
                _bhagService.Update(entityModel);
            }
            else { _bhagService.Insert(entityModel); }
            _unitOfWorkAsync.SaveChanges();
        }

        public void SaveBhagMilestones(BhagMilestoneViewModel model)
        {
            foreach (var item in model.BhagMilestoneViewModelList)
            {
                var entityModel = new BhagMilestone();
                if (!string.IsNullOrEmpty(item.BhagMilestoneName))
                {
                    entityModel.BhagId = model.BhagId;
                    entityModel.BhagMilestoneId = item.BhagMilestoneId;
                    entityModel.BhagMilestoneName = item.BhagMilestoneName;
                    entityModel.CompletionYearTarget = item.CompletionYearTarget;
                    entityModel.Status = item.Status;
                    entityModel.CreatedDate = DateTime.UtcNow;
                    entityModel.CreatedBy = model.RequestingUserId ?? 0;
                    entityModel.DisplayOrder = item.DisplayOrder;
                    if (item.BhagMilestoneId != 0 && item.BhagMilestoneId != null)
                    {
                        entityModel.UpdatedDate = DateTime.Now;
                        _bhagMilestoneService.Update(entityModel);
                    }
                    else { _bhagMilestoneService.Insert(entityModel); }

                }
            }
            _unitOfWorkAsync.SaveChanges();
        }

        public void DeleteBhagMilestone(int bhagId, int bhagMilestoneId)
        {
            var entityModel = _bhagMilestoneService.Query(x => x.BhagId == bhagId && x.BhagMilestoneId == bhagMilestoneId).Select().FirstOrDefault();
            if (entityModel != null)
            {
                entityModel.DeletedDate = DateTime.UtcNow;
                _bhagMilestoneService.Update(entityModel);
                _unitOfWorkAsync.SaveChanges();
            }
        }

        public List<BhagMilestoneViewModel> GetBhagMilestone(int userId, int bhagId)
        {

            var query = _bhagMilestoneService.Query(x => x.DeletedDate == null && x.BhagId == bhagId).Select(x => new BhagMilestoneViewModel
            {
                BhagId = x.BhagId,
                BhagMilestoneId = x.BhagMilestoneId,
                BhagMilestoneName = x.BhagMilestoneName,
                CompletionYearTarget = x.CompletionYearTarget,
                Status = x.Status,
                DisplayOrder = x.DisplayOrder

            }).OrderBy(x => x.DisplayOrder).ToList();

            return query;
        }

        //get Bhag FirstOrDefault Record from database 
        public BhagViewModel GetBhagRecord(int userid)
        {
            var model = new BhagViewModel();
            var bhagRecord = _bhagService.Query(x => x.UserId == userid && x.DeletedDate == null).Select().FirstOrDefault();
            if (bhagRecord == null)
            {
                return null;
            }
            model.BhagId = bhagRecord.BhagId;
            model.BhagName = bhagRecord.BhagName;
            model.CompletionYearTarget = bhagRecord.CompletionYearTarget;
            return model;

        }
        public void DeleteBhag(int bhagId, int userid)
        {
            var entityModel = _bhagService.Query(x => x.BhagId == bhagId && x.UserId == userid).Select().FirstOrDefault();
            if (entityModel != null)
            {
                entityModel.DeletedDate = DateTime.UtcNow;
                _bhagService.Update(entityModel);
            }
            _unitOfWorkAsync.SaveChanges();


        }
        public BioMeasurementPaginationViewModelFormatted GetBiometricInformationList(int userId, int pageIndex, int pageSize, string direction, string field, string seartchText)
        {
            PPNContext ent = new PPNContext();
            var result = new BioMeasurementPaginationViewModelFormatted();
            result.BiometricInformationViewModelList = new List<BioMeasurementViewModelFormatted>();

            var measurement = _bioMeasurementService.Query(x => x.UserId == userId && x.DeletedDate == null).Select().OrderByDescending(x => x.MeasurementDate).ToList();
            var bioMeasurementIds = measurement.Select(x => x.BioMeasurementId).ToList();

            var biometricInformationViewModelList = measurement.Select(x => new BioMeasurementViewModelFormatted()
            {
                BioMeasurementId = x.BioMeasurementId,
                MeasurementDate = x.MeasurementDate,
                UserId = x.UserId
            }).OrderByDescending(x => x.MeasurementDate).ToList();

            var allBiometricDetails = (from md in ent.BioMeasurementDetails
                                       join c in ent.BioCategory on md.BioCategoryId equals c.BioCategoryId
                                       join m in ent.BioMeasurement on md.BioMeasurementId equals m.BioMeasurementId
                                       where bioMeasurementIds.Contains(md.BioMeasurementId) && m.DeletedDate == null
                                       group md by new { m.MeasurementDate, md.BioMeasurementId, md.MeasurementValue, md.MeasurementUnitId, md.BioMeasurementDetailId, c.CategoryName, md.BioCategoryId, c.LookUpName, c.DisplayOrder, c.ShortName } into g
                                       select new UserBiometrics
                                       {
                                           BioMeasurementId = g.Key.BioMeasurementId,
                                           BioMeasurementDetailsId = g.Key.BioMeasurementDetailId,
                                           MeasurementName = g.Key.CategoryName,
                                           BioMeasurementValue = g.Key.MeasurementValue,
                                           BioCategoryId = g.Key.BioCategoryId,
                                           LookUpName = g.Key.LookUpName,
                                           ShortName = g.Key.ShortName,
                                           MeasurementDate = g.Key.MeasurementDate

                                       }).OrderByDescending(x => x.MeasurementDate);
            foreach (var item in biometricInformationViewModelList.OrderByDescending(x => x.MeasurementDate))
            {
                item.UserBiometrics = allBiometricDetails.Where(x => x.BioMeasurementId == item.BioMeasurementId).ToList();

                result.BiometricInformationViewModelList.Add(item);
            }
            var data = new PagedList<BioMeasurementViewModelFormatted>(result.BiometricInformationViewModelList, pageIndex - 1, pageSize);
            var model = new BioMeasurementPaginationViewModelFormatted();
            if (direction == "desc")
            {
                model.BiometricInformationViewModelList = data.OrderBy(x => x.MeasurementDate).ToList();

            }
            else
            {
                model.BiometricInformationViewModelList = data.OrderByDescending(x => x.MeasurementDate).ToList();
            }
            var pagination = new Pagination
            {
                PageNumber = data.PageIndex,
                PageSize = data.PageSize,
                TotalRecords = data.TotalCount
            };
            model.Pagination = pagination;
            return model;
        }
        public void SaveBiometricInformation(BioMeasurementViewModel model, bool updateUserProfile)
        {
            try
            {
                _unitOfWorkAsync.BeginTransaction();
                var measurementEntity = new BioMeasurement();
                measurementEntity.UserId = model.UserId ?? 0;
                measurementEntity.CreatedBy = model.RequestingUserId;
                measurementEntity.MeasurementDate = model.MeasurementDate;
                measurementEntity.BioMeasurementId = model.BioMeasurementId;
                measurementEntity.CreatedDate = DateTime.UtcNow;
                if (model.BioMeasurementId > 0)
                {
                    measurementEntity.UpdatedDate = DateTime.UtcNow;
                    _bioMeasurementService.Update(measurementEntity);
                }
                else { _bioMeasurementService.Insert(measurementEntity); }

                foreach (var item in model.BioMeasurementViewModelList)
                {
                    var measurementDetailsEntity = new BioMeasurementDetails(measurementEntity)
                    {
                        BioMeasurementId = measurementEntity.BioMeasurementId,
                        MeasurementValue = item.BioMeasurementValue,
                        BioMeasurementDetailId = item.BioMeasurementDetailsId,
                        BioCategoryId = item.BioCategoryId,
                        MeasurementUnitId = null
                    };
                    // item.MeasurementUnitId;

                    if (updateUserProfile && item.BioMeasurementValue > 0)
                    {
                        var biocat = _bioCatagoryService.Query(x => x.BioCategoryId == item.BioCategoryId && (x.LookUpName == "bodyweight" || x.LookUpName == "height")).Select().FirstOrDefault();
                        if (biocat != null)
                        {
                            var user = _userProfileService.GetById(model.UserId);
                            switch (biocat.LookUpName)
                            {
                                case "bodyweight":
                                    user.Weight = item.BioMeasurementValue;
                                    break;
                                case "height":
                                    user.Height = Convert.ToInt32(item.BioMeasurementValue);
                                    break;
                            }
                            _userProfileService.Update(user);
                        }

                    }
                    if (item.BioMeasurementDetailsId > 0)
                    {
                        _bioMeasurementDetailsService.Update(measurementDetailsEntity);
                    }
                    else { _bioMeasurementDetailsService.Insert(measurementDetailsEntity); }
                }
                _unitOfWorkAsync.SaveChanges();
                _unitOfWorkAsync.Commit();
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                _unitOfWorkAsync.Rollback();
            }

        }
        public void DeleteBiometricInformation(int bioMeasurementId, int userid)
        {
            var bioMeasurementEntity = _bioMeasurementService.Query(x => x.BioMeasurementId == bioMeasurementId && x.UserId == userid).Select().FirstOrDefault();
            if (bioMeasurementEntity != null)
            {
                bioMeasurementEntity.DeletedDate = DateTime.UtcNow;
                _bioMeasurementService.Update(bioMeasurementEntity);
            }
            _unitOfWorkAsync.SaveChanges();

        }
        public BioMeasurementViewModel GetCurrentBiometric(int userId)
        {

            var query = new List<BioMeasurementViewModel>();
            var ids = _bioCatagoryService.Query(x => x.IsActive == true && x.DeletedDate == null).Select(x => x.BioCategoryId).ToList();
            var bioCategory = _bioCatagoryService.Query(x => x.IsActive == true && x.DeletedDate == null).Select().ToList();
            var measurement = _bioMeasurementService.Query(x => x.UserId == userId && x.DeletedDate == null).Select().OrderByDescending(x => x.MeasurementDate).ToList();
            foreach (var item in ids)
            {
                var viewmodel = new BioMeasurementViewModel();
                var data = _bioMeasurementDetailsService.Query(x => x.BioMeasurement.UserId == userId && x.BioCategoryId == item && x.MeasurementValue != null && x.BioMeasurement.DeletedDate == null).
                    Select(x => new { BioMeasurementId = x.BioMeasurementId, BioMeasurementValue = x.MeasurementValue, BioCategoryId = x.BioCategoryId, MeasurementDate = x.BioMeasurement.MeasurementDate, BioMeasurementDetailsId = x.BioMeasurementDetailId })
                    .OrderByDescending(x => x.MeasurementDate).FirstOrDefault();

                if (data == null)
                {
                    data = _bioMeasurementDetailsService.Query(x => x.BioMeasurement.UserId == userId && x.BioCategoryId == item && x.BioMeasurement.DeletedDate == null).
                  Select(x => new { BioMeasurementId = x.BioMeasurementId, BioMeasurementValue = x.MeasurementValue, BioCategoryId = x.BioCategoryId, MeasurementDate = x.BioMeasurement.MeasurementDate, BioMeasurementDetailsId = x.BioMeasurementDetailId })
                  .OrderByDescending(x => x.MeasurementDate).FirstOrDefault();
                }
                if (data != null)
                {
                    viewmodel.BioMeasurementId = Convert.ToInt32(data.BioMeasurementId);
                    viewmodel.BioMeasurementValue = data.BioMeasurementValue;
                    viewmodel.BioCategoryId = item;
                    viewmodel.MeasurementDate = data.MeasurementDate;
                    viewmodel.BioMeasurementDetailsId = data.BioMeasurementDetailsId;
                    query.Add(viewmodel);
                }

            }
            var result = (from m in measurement
                          join md in query on m.BioMeasurementId equals md.BioMeasurementId
                          join c in bioCategory on md.BioCategoryId equals c.BioCategoryId
                          select new BioMeasurementViewModel
                          {
                              BioMeasurementId = m.BioMeasurementId,
                              BioMeasurementDetailsId = md.BioMeasurementDetailsId,
                              MeasurementDate = m.MeasurementDate,
                              MeasurementName = c.CategoryName,
                              BioMeasurementValue = md.BioMeasurementValue,
                              BioCategoryId = c.BioCategoryId,
                              LookUpName = c.LookUpName,
                              DisplayOrder = c.DisplayOrder

                          }).OrderBy(m => m.DisplayOrder).ThenByDescending(x => x.MeasurementDate).ToList();



            foreach (var item in bioCategory.Where(x => !(result.Select(y => y.BioCategoryId)).Contains(x.BioCategoryId)))
            {
                result.Add(new BioMeasurementViewModel
                {
                    BioCategoryId = item.BioCategoryId,
                    LookUpName = item.LookUpName,
                    MeasurementName = item.CategoryName
                });

            }
            var model = new BioMeasurementViewModel { BioMeasurementViewModelList = result };
            return model;
        }
        public List<BioMeasurementViewModel> GetMesurementListFilterBiometriAttribute(int userId, int bioCategoryId, int year, int month)
        {
            var result = new List<BiometricInformationViewModel>();
            var bioMeasureDetailsInner = PredicateBuilder.True<BioMeasurementDetails>();
            var bioMeasurementInner = PredicateBuilder.True<BioMeasurement>();
            var isMonth = false;

            var lookUpName = _bioCatagoryService.Query(x => x.BioCategoryId == bioCategoryId).Select(x => x.LookUpName).FirstOrDefault();

            if (lookUpName == "bloodpressure")
            {
                bioMeasureDetailsInner = bioMeasureDetailsInner.And(p => p.BioMeasurement.MeasurementDate.Month == month);
            }
            bioMeasureDetailsInner = bioMeasureDetailsInner.And(p => p.BioCategoryId == bioCategoryId
                && p.BioMeasurement.UserId == userId && p.BioMeasurement.DeletedDate == null
                && p.MeasurementValue != null
                && p.BioMeasurement.MeasurementDate.Year == year);
            if (month != -1)
            {
                isMonth = true;
                bioMeasureDetailsInner = bioMeasureDetailsInner.And(p => p.BioMeasurement.MeasurementDate.Month == month);
            }

            var query = _bioMeasurementDetailsService.Query(bioMeasureDetailsInner).Select(x => new BioMeasurementViewModel
            {
                BioCategoryId = x.BioCategoryId,
                MeasurementDate = x.BioMeasurement.MeasurementDate,
                BioMeasurementValue = x.MeasurementValue,
                BioMeasurementDetailsId = x.BioMeasurementDetailId,
                IsMonth = isMonth,
                LookUpName = lookUpName


            }).OrderBy(m => m.MeasurementDate).ToList();




            return query;

        }

        public List<SelectModelLookupName> GetUnifromLookUp(int sportsId)
        {
            var data = _uniformServices.Query(x => x.SportsId == sportsId && x.DeletedDate == null && x.IsActive)
                .Select(
                    x =>
                        new SelectModelLookupName
                        {
                            Id = x.UniformId,
                            Name = x.UniformName,
                            LookupName = x.LookupName,
                            SizeType = x.SizeType
                        }).OrderBy(x => x.Name).ToList();
            return data;
        }

        public List<UserUniformModel> GetUserUniform(int sportsId, int userId = 0, int playerId = 0)
        {
            var numberOfUniformsOfSport = _uniformServices.Query(x => x.SportsId == sportsId && x.DeletedDate == null).Select(x => x.IsActive == true).Count();

            var data =
                _playerUniformMeasurementServices.Query(
                    x => x.UserId == userId && x.DeletedDate == null && x.Uniforms.SportsId == sportsId)
                    .Select(
                        x =>
                            new UserUniformModel
                            {
                                SizeMeasurement = x.SizeMeasurement,
                                UniformId = x.UniformId,
                                CreatedDate = x.CreatedDate,
                                UserId = x.UserId,
                                UserUniformId = x.UserUniformId
                            })
                    .OrderByDescending(x => x.CreatedDate).Take(numberOfUniformsOfSport).ToList();
            return data;


        }

        public void SavePlayerUniformData(List<UserUniformMeasurement> lstOfUniformData, int userId, int? sportsId, string jerseyNumber)
        {
            foreach (var item in lstOfUniformData)
            {
                item.UserId = userId;
                item.CreatedDate = DateTime.Now;
                _playerUniformMeasurementServices.Insert(item);
            }

            if (!string.IsNullOrEmpty(jerseyNumber))
            {
                var data = _playerDraftService.Query(x => x.UserId == userId && x.SportsId == sportsId).Select().FirstOrDefault();
                data.PreferredJerseyNumber = jerseyNumber;
                _playerDraftService.Update(data);
            }

            _unitOfWorkAsync.SaveChanges();
        }

        public CommonResponseModel SaveGoal(GoalViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var userId = user.UserId;
            if (model.UserId.HasValue && model.UserId > 0)
            {
                userId = model.UserId ?? 0;
            }

            var data = new GoalInputModel
            {
                ActionType = model.PlayerGoalId <= 0 ? "ADD" : "UPDATE",
                PlayerGoalId = model.PlayerGoalId,
                GoalName = model.GoalName,
                UserId = userId,
                PBTemplateCategoryId = model.PBTemplateCategoryId,
                PBActivityId = model.PBActivityId,
                InitialMeasurement = model.InitialMeasurement,
                TargetMeasurement = model.TargetMeasurement,
                MeasurementTypeId = model.MeasurementTypeId,
                MeasurementUnitId = model.MeasurementUnitId,
                StartDate = model.StartDate,
                TargetDate = model.TargetDate,
                RequestingUserId = user.UserId,
                IsComplete = model.IsComplete,
                MsgText = "",
                MsgType = "",
                ReturnPrimaryID = ""
            };
            _goalService.Update(ref data);
            var returnmodel = new CommonResponseModel();
            if (data.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } };
            returnmodel.Data = data.ReturnPrimaryID;
            return returnmodel;

        }

        public CommonResponseModel GoalDelete(int id)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var data = new GoalInputModel
            {
                ActionType = "DELETE",
                PlayerGoalId = id,
                RequestingUserId = user.UserId
            };
            _goalService.Update(ref data);
            var returnmodel = new CommonResponseModel();
            if (data.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } };
            returnmodel.Data = data.ReturnPrimaryID;
            return returnmodel;
        }

        public GoalDetailModel GetGoalDetails(int id)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            return _goalService.Get(id, user.UserId);
        }

        public GoalPagination GetGoals(GoalPaginationInputModel model, int? userId = 0)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var _userId = user.UserId;
            if (userId > 0)
            {
                _userId = userId ?? 0;
            }

            model.UserId = _userId;
            model.RequestingUserId = user.UserId;
            return _goalService.GetGoals(model);
        }

        public CommonResponseModel SaveGoalMeasurement(GoalMeasurementViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new GoalMeasurementInputModel();
            if (model.PlayerGoalMeasurementId > 0)
            {
                var goalMeasurementInputModel = new GoalMeasurementInputModel
                {
                    ActionType = "UPDATE",
                    PlayerGoalId = model.PlayerGoalId,
                    PlayerGoalMeasurementId = model.PlayerGoalMeasurementId,
                    // MeasuredDate = Convert.ToDateTime(model.MeasuredDate).ToUniversalTime(),
                    MeasuredDate = model.MeasuredDate,
                    MeasuredValue = model.MeasuredValue,
                    RequestingUserId = user.UserId,
                    MsgText = "",
                    MsgType = "",
                    ReturnPrimaryID = ""
                };

                data = goalMeasurementInputModel;
                _goalService.UpdateMeasuremet(ref data);
            }
            else
            {
                GoalMeasurementPaginationInputModel searchModel = new GoalMeasurementPaginationInputModel
                {
                    PlayerGoalId = model.PlayerGoalId ?? 0,
                    MeasuredDate = model.MeasuredDate,
                    ShowAll = true,
                    ShowDeleted = false
                };
                var goalMeasurementList = GetGoalMeasurements(searchModel);
                if (!goalMeasurementList.GoalMeasurement.Any())
                {
                    var goalMeasurementInputModel = new GoalMeasurementInputModel
                    {
                        ActionType = "ADD",
                        PlayerGoalId = model.PlayerGoalId,
                        PlayerGoalMeasurementId = model.PlayerGoalMeasurementId,
                        MeasuredDate = model.MeasuredDate,
                        MeasuredValue = model.MeasuredValue,
                        RequestingUserId = user.UserId,
                        MsgText = "",
                        MsgType = "",
                        ReturnPrimaryID = ""
                    };
                    data = goalMeasurementInputModel;
                    _goalService.UpdateMeasuremet(ref data);
                }
                else
                {
                    data.MsgType = "Error";
                    data.MsgText = "Multiple Measurements cannot be added on same date";
                }
            }

            var returnmodel = new CommonResponseModel();
            if (data.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } };
            returnmodel.Data = data.ReturnPrimaryID;
            return returnmodel;
        }

        public CommonResponseModel GoalMeasurementDelete(int id)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var data = new GoalMeasurementInputModel
            {
                ActionType = "DELETE",
                PlayerGoalMeasurementId = id,
                RequestingUserId = user.UserId
            };
            _goalService.UpdateMeasuremet(ref data);
            var returnmodel = new CommonResponseModel();
            if (data.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } };
            returnmodel.Data = data.ReturnPrimaryID;
            return returnmodel;
        }

        public GoalDetailModel GetGoalMeasurementDetails(int id)
        {
            throw new NotImplementedException();
        }

        public GoalMeasurementPagination GetGoalMeasurements(GoalMeasurementPaginationInputModel searchModel)
        {

            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            searchModel.RequestingUserId = user.UserId;
            return _goalService.GetGoalMeasuremet(searchModel);
        }

        public void SaveBhagMilestone(BhagMilestoneViewModel model)
        {
            var entityModel = new BhagMilestone
            {
                BhagMilestoneId = model.BhagMilestoneId,
                BhagId = model.BhagId,
                BhagMilestoneName = model.BhagMilestoneName,
                CompletionYearTarget = model.CompletionYearTarget,
                Status = model.Status,
                CreatedDate = DateTime.UtcNow,
                CreatedBy = model.RequestingUserId ?? 0
            };
            if (model.BhagMilestoneId != 0)
            {
                _bhagMilestoneService.Update(entityModel);
            }
            else { _bhagMilestoneService.Insert(entityModel); }
            _unitOfWorkAsync.SaveChanges();
        }


        #region player BioMeasurement
        public List<SelectModelLookupName> GetBioCatagoryList()
        {
            var resutl = _bioCatagoryService.Query(m => m.DeletedDate == null && m.IsActive == true).Select(m => new SelectModelLookupName()
            {
                Id = m.BioCategoryId,
                Name = m.CategoryName,
                LookupName = m.LookUpName,
                DisplayOrder = m.DisplayOrder ?? 0

            }).OrderBy(m => m.DisplayOrder).ToList();
            return resutl;
        }

        public CommonResponseModel GetBiometricsKpm(int kpmCategoryId, int userId, int kpmYear)
        {
            throw new NotImplementedException();
        }

        #endregion player BioMeasurement

    }
}