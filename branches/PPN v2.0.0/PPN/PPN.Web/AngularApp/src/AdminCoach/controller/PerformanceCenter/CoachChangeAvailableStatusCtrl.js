
(function (module) {

    module.controller('CoachChangeAvailableStatusCtrl', ['$scope', 'API', '$window', '$timeout',
    function ($scope, API, $window, $timeout) {

        var isMobNTab = global.isTabOrMobile;
        $scope.isTabNMob = false;
        if (isMobNTab) {
            $scope.isTabNMob = true;
        }
        if (localStorage._UserType == 'Coach') {
            $scope.isCoach = true;
        }
        var d = new Date();
        var retriveDateFormate = (d.getMonth() + 1) + "/" + d.getDate() + "/" + d.getFullYear();
        var Today = moment(retriveDateFormate).format("MM/DD/YYYY");
       
        $scope._availableModel = {
            AvailableDate: Today
        };
        var _orgId = 0;
        if (localStorage._OrgId && localStorage._OrgId !== '0') {
            _orgId = localStorage._OrgId;
        }
        _sportsID = 0;
        if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
            _sportsID = localStorage._OrgSportsId;
        }
        $scope._newNote = {
            StartDate: '',
            EndDate: '',
            AvailabilityId: 0,
            Note: '',
            InjuryTypeId: '',
            InjuryStatusId: '',
            IsShowInjury: false,
            InjuryTypeLookupList: [],
            InjuryStatusLookupList: [],
            SportsId: _sportsID
        };
        $scope.userUnavailableModel = {};
        $scope.GetAvailableList = [];
        var AvailableList = function () {
            API.get("/AvailableState").then(function (data) {
                //alert($scope.userUnavailableModel.AvailState);
                $scope.GetAvailableList = data;
                $scope._newNote.AvailableId = ($scope.GetAvailableList.length > 0) ? $scope.GetAvailableList[0].Id : '';
                if ($scope.userUnavailableModel.AvailState && $scope.userUnavailableModel.AvailState != 'Available') {
                    var model = {
                        "Id": 0,
                        "Value": "Available",
                        "LookupName": "available"
                    };
                    $scope.GetAvailableList.unshift(model);
                }
            });
        };
        var injuryStatusLookupGet = function () {
            API.get('/SportsType/InjuryStatusLookupGet/' + _sportsID).then(function (data) {
                if (data && data.Data.length) {
                    $scope._newNote.InjuryStatusLookupList = data.Data;
                }
            }, function (res) {
                console.log(res);
            });
        };
        var injuryTypeLookupGet = function () {
            API.get('/SportsType/InjuryTypeLookupGet/' + _sportsID).then(function (data) {
                if (data && data.Data.length) {
                    $scope._newNote.InjuryTypeLookupList = data.Data;
                }
            }, function (res) {
                console.log(res);
            });
        };
        $scope.unavailableReasonChange = function (currentId) {
            var reasonName = '';
            if ($scope.GetAvailableList.length) {
                reasonName = global.getMatchedPropertyByProperty($scope.GetAvailableList, "Id", currentId, "LookupName");
            }
            if (reasonName == 'injured') {
                $scope.unavailableLbl = "Injury Date"
                $scope._newNote.IsShowInjury = true;
            } else {
                $scope.unavailableLbl = "Unavailable From";
                $scope._newNote.IsShowInjury = false;
                $scope._newNote.InjuryTypeId = '';
                $scope._newNote.InjuryStatusId = '';
            }
            if (reasonName && reasonName == 'available') {
                $scope.availabeUnaviableLbl = "Set Available";
                $scope.headerText = "Set Available";
                $scope.isSelectAvailable = true;
            } else {
                $scope.availabeUnaviableLbl = "Unavailable Reason";
                $scope.headerText = "Set Unavailable";
                $scope.isSelectAvailable = false;
            }
        };
        function fn_DateCompare(DateA, DateB) {
            var a = new Date(DateA);
            var b = new Date(DateB);
            var msDateA = Date.UTC(a.getFullYear(), a.getMonth() + 1, a.getDate());
            var msDateB = Date.UTC(b.getFullYear(), b.getMonth() + 1, b.getDate());

            if (parseFloat(msDateA) < parseFloat(msDateB))
                return -1;  // lt
            else if (parseFloat(msDateA) == parseFloat(msDateB))
                return 0;  // eq
            else if (parseFloat(msDateA) > parseFloat(msDateB))
                return 1;  // gt
            else
                return null;  // error
        }
        $scope.ChangeAvailableStatus = function () {
            if ($scope.isSelectAvailable) {
                var model = {};
                model.AvailableDate = $scope.userUnavailableModel.AvailableDate;
                model.UserUnavailableId = $scope.userUnavailableModel.UserUnavailableId;
                model.OrganizationId = _orgId;
                model.AvailableDate = $scope._availableModel.AvailableDate;
                model.UserTimezone = global.userTimezoneOffset;
                API.post("/CoachProfile/ChangeUserAvailabilityAvailable", JSON.stringify(model)).then(function (data) {
                    $scope.$parent.callGetUserInfo();
                    $scope.isSelectAvailable = false;
                    $scope.availabeUnaviableLbl = "Unavailable Reason";
                    $scope.headerText = "Set Unavailable";
                    $scope.CoachChangeAvailableStatusSliderCloseBtn();
                });
            } else {
                var isModelValid = true;
                var result = fn_DateCompare($scope._newNote.StartDate, $scope._newNote.EndDate);
                if (result == 1) {
                    alert('Please check start  and end date');
                    isModelValid = false;
                }
                if (isModelValid) {
                    var model = {};
                    model.StartDate = $scope._newNote.StartDate;
                    model.EndDate = $scope._newNote.EndDate;
                    model.AvailabilityId = $scope._newNote.AvailabilityId;
                    model.Note = $scope._newNote.Note;
                    model.InjuryStatusId = $scope._newNote.InjuryStatusId;
                    model.InjuryTypeId = $scope._newNote.InjuryTypeId;
                    model.OrgId = _orgId;
                    model.UserTimezone = global.userTimezoneOffset;
                    API.post("/CoachProfile/ChangeUserAvailabilityV2", JSON.stringify(model)).then(function (data) {
                        $scope.$parent.callGetUserInfo();
                        global.slideModalShow('#CoachChangeAvailableStatusSlider', '.page-header', 'S');
                        $('#CoachChangeAvailableStatusSlider.popupSlide').removeAttr('size');
                    });
                }
            }
        };
        $scope.$on('sliderOpenChangeAvailableStatus', function (evt, data) {
          
            console.log(data);
            //$scope.userUnavailableModel = data;

            angular.copy(data, $scope.userUnavailableModel);
            $scope.availabeUnaviableLbl = "Unavailable Reason";
            $scope.headerText = "Set Unavailable";
            $scope.unavailableLbl = "Unavailable From";
            injuryStatusLookupGet();
            injuryTypeLookupGet();
            AvailableList();

            if ($scope.userUnavailableModel.AvailableId) {
                $timeout(function () {
                    $scope.unavailableReasonChange($scope.userUnavailableModel.AvailableId);
                }, 1000);
            }
            if ($scope.userUnavailableModel.FromDate) {
                $scope._newNote.StartDate = moment.utc($scope.userUnavailableModel.FromDate).format("MM/DD/YYYY");
            } else {
                $scope._newNote.StartDate = Today;
            }
            if ($scope.userUnavailableModel.ToDate) {
                $scope._newNote.EndDate = moment.utc($scope.userUnavailableModel.ToDate).format("MM/DD/YYYY");
            } else {
                var d = new Date();
                var retriveDateFormate = (d.getMonth() + 1) + "/" + (d.getDate() + 1) + "/" + d.getFullYear();
                var endDatePlusOneDay = moment(retriveDateFormate).format("MM/DD/YYYY");
                $scope._newNote.EndDate = endDatePlusOneDay;
            }
            if ($scope.userUnavailableModel.AvailableId) {
                $scope._newNote.AvailabilityId = $scope.userUnavailableModel.AvailableId;
            }
            if ($scope.userUnavailableModel.InjuryStatusId) {
                $scope._newNote.InjuryStatusId = $scope.userUnavailableModel.InjuryStatusId;
            }
            if ($scope.userUnavailableModel.InjuryTypeId) {
                $scope._newNote.InjuryTypeId = $scope.userUnavailableModel.InjuryTypeId;
            }
            $scope._newNote.Note = $scope.userUnavailableModel.Remarks;
            $timeout(function () {
                global.slideModalShow('#CoachChangeAvailableStatusSlider', '.page-header', 'S');
            }, 500);
        });
        $scope.CoachChangeAvailableStatusSliderCloseBtn = function () {
            global.slideModalShow('#CoachChangeAvailableStatusSlider', '.page-header', 'S');
            $('#CoachChangeAvailableStatusSlider.popupSlide').removeAttr('size');
        };

    }]);

})(angular.module('AdminCoachModuleSPA'));

