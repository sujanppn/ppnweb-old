
(function (module) {


    module.controller('AttendanceContractOfferCtrl', ['$scope', 'API', 'dialogService', '$location', '$window', 'SchedulerService', '$route', 'ServicesForScheduleDate',
        function ($scope, API, dialogService, $location, $window, SchedulerService, $route, ServicesForScheduleDate) {

            var _orgId = 0;
            var _orgSportsId = 0;
            if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
                _orgId = localStorage['_OrgId'];
            }

            if (localStorage['_OrgSportsId'] && localStorage['_OrgSportsId'] !== '0') {
                _orgSportsId = localStorage['_OrgSportsId'];
            }



            $scope.positionList = [];
            var getPositionList = function () {
                API.get("/SportsType/GetSportPositions/" + _orgSportsId).then(function (data) {
                    $scope.positionList = data;
                });
            }; getPositionList();
            $scope.IsCheckAttendanceTrue = false;
            var initRegistrarEditModel = function () {
                $scope._registrantEditModel = {
                    PhoneNumber: '',
                    Email: '',
                    OfferedPositionId: 0,
                    Paid: false,
                    Amount: '',
                    ContractStatusId: 0,
                    ContractType: '',
                    ContractChangedDate: '',
                    TryOutId: '',
                    UserId: '',
                    FullName: '',
                    TryOutNumber: '',
                    Age: '',
                    GraduationYear: '',
                    PositionId: 0,
                    PositionName: '',
                    SeasonTeamName: '',
                    PlayingCategoryName: '',
                    Ratings: '',
                    ContractStatusName: '',
                    HasAttend: false,
                    UserProfileImage: ''
                }

            }; initRegistrarEditModel();

            var getPositionDataSource = function () {
                $scope.positionDataSource = new kendo.data.DataSource({
                    transport: {
                        read: function (e) {
                            var temPositionList = [{ Id: 0, Value: 'None' }];
                            for (var i = 0; i < $scope.positionList.length; i++) {
                                temPositionList.push({ Id: $scope.positionList[i].Id, Value: $scope.positionList[i].Value });
                            }
                            e.success(temPositionList);
                        }
                    }
                });
            };

            var getEvaluation = function () {
                API.get("/Scheduler/GetContractStatus/evaluation").then(function (data) {
                    var temEvaluationList = [{ Id: 0, Value: 'None' }];
                    for (var i = 0; i < data.length; i++) {
                        temEvaluationList.push({ Id: data[i].Id, Value: data[i].Value });
                    }
                    $scope.contractStatusDataSource = temEvaluationList;
                });
            }

            $scope._editContract = function (tryoutId) {
                initRegistrarEditModel();
                getEvaluation();
                getPositionDataSource();

                API.get('/Scheduler/GetTryoutPlayerDetail/' + tryoutId).then(function (data) {

                    $scope._registrantEditModel = data;
                    $scope._registrantEditModel.TryOutId = tryoutId;
                    $scope.userImg = data.UserProfileImage;
                    if ($scope._registrantEditModel.Amount === null) {
                        $scope._registrantEditModel.Amount = 0;
                    }
                    if ($scope.userImg === undefined || $scope.userImg === null || $scope.userImg === '') {
                        $scope.userImg = baseURL + '/Content/assets/images/ppn/user.jpg';
                    }

                    $scope.hasAttendedFlag = $scope._registrantEditModel.HasAttended;

                });

                global.slideModalShow('#openAttendenceContractOfferSlider', '.page-header', 'S');
            };
            var callBackFunction = null;

            $scope.$on('openAttendenceContractOfferSlider', function (event, data, calBackFun) {

                callBackFunction = calBackFun;
                $scope.IsCheckAttendanceTrue = data.IsCheckAttendanceFlag;
                $scope._editContract(data.TryOutId);

            });

            $scope.SaveRegistrantData = function () {

                var otherPositionIds = $scope._registrantEditModel.OtherPositionIds;
                if (otherPositionIds === null || otherPositionIds.length === 0) {
                    otherPositionIds = "";
                }
                if ($scope._registrantEditModel.OfferedPositionId === 0) {
                    $scope._registrantEditModel.OfferedPositionId = null;
                }
                if ($scope._registrantEditModel.ContractStatusId === 0) {
                    $scope._registrantEditModel.ContractStatusId = null;
                }

                var regModel = {
                    TryoutId: $scope._registrantEditModel.TryOutId,
                    HasAttended: $scope._registrantEditModel.HasAttended,
                    ContractStatusId: $scope._registrantEditModel.ContractStatusId,
                    OfferedPositionId: $scope._registrantEditModel.OfferedPositionId,
                    Paid: $scope._registrantEditModel.Paid,
                    Amount: $scope._registrantEditModel.Amount,
                    TryoutNumber: $scope._registrantEditModel.TryOutNumber,
                    OtherPositionIds: otherPositionIds.toString()
                };

                API.post('/Scheduler/TryoutPlayerUpdate', JSON.stringify(regModel)).then(function (data) {
                    $scope.$parent.reloadRegistrantGridFromParent();

                    if (callBackFunction) {
                        callBackFunction();
                    }

                    $scope.openAttendenceContractOfferSliderCloseBtn();
                });
            };

            $scope.openAttendenceContractOfferSliderCloseBtn = function () {
                global.slideModalShow('#openAttendenceContractOfferSlider', '.page-header', 'S');
                $('#openAttendenceContractOfferSlider.popupSlide').attr('size', '');
            }

            $scope.openAttendenceContractOfferSliderCompExp = function () {
                global.slideModalMinMax('#openAttendenceContractOfferSlider', '.page-header', 'S');

            }


        }]);

})(angular.module("AdminCoachModuleSPA"));