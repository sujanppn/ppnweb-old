
(function () {

    angular.module('PlayerModuleSPA').controller('PlayerChangeAvailableStatusCtrl', ['$scope', 'API', '$window', 'blockUI', '$timeout', 'inform', '$compile', 'localStorageService',
        function ($scope, API, $window, blockUI, $timeout, inform, $compile, localStorageService) {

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
            $scope._newNotes = {};
            $scope._availableModel = {
                AvailableDate: Today
            };
            var _sportsID = 0;
            $scope._sportsName = '';
            if (localStorage._SelectedSportsId && localStorage._SelectedSportsId !== '0') {
                _sportsID = localStorage._SelectedSportsId;
                $scope._sportsName = localStorage._SelectedSportsName.toLowerCase();
            }

            // if parent 
            if (localStorage._UserType) {
                $scope._userType = localStorage._UserType;
            }
            var _selectedChildUserId = 0;
            var _selectedSportsId = 0;
            var _isParent = false;
            if ($scope._userType === "Parent") {
                _isParent = true;
                _selectedChildUserId = localStorageService.getSelectdChildUserId();
                _selectedSportsId = localStorage['_SelectedSportsId'];
            }
            //

            $scope._userUnavailablePlayerModel = {};
            $scope._newNote = {
                StartDate: Today,
                EndDate: Today,
                AvailabilityId: '',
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
                    $scope.GetAvailableList = data;
                    $scope._newNote.AvailableId = ($scope.GetAvailableList.length > 0) ? $scope.GetAvailableList[0].Id : '';
                    if ($scope._userUnavailablePlayerModel.AvailState && $scope._userUnavailablePlayerModel.AvailState != 'Available') {
                        var model = {
                            "Id": 0,
                            "Value": "Available",
                            "LookupName": "available"
                        };
                        $scope.GetAvailableList.unshift(model);
                    }
                });
            }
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
                    model.AvailableDate = $scope._availableModel.AvailableDate;
                    model.SportsId = _sportsID;
                    model.UserUnavailableId = $scope._userUnavailablePlayerModel.UserUnavailableId;
                    model.UserTimezone = global.userTimezoneOffset;
                    API.post("/Profile/ChangeUserAvailabilityAvailable", JSON.stringify(model)).then(function (data) {
                        $scope.$parent.callgetUserInfoFun();
                        $scope.isSelectAvailable = false;
                        $scope.availabeUnaviableLbl = "Unavailable Reason";
                        $scope.headerText = "Set Unavailable";
                        global.slideModalShow('#PlayerChangeAvailableStatusSlider', '.page-header', 'S');
                        $('#PlayerChangeAvailableStatusSlider.popupSlide').removeAttr('size');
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
                        model.AvailabilityId = $scope._newNote.AvailabilityId;
                        model.EndDate = $scope._newNote.EndDate;
                        model.StartDate = $scope._newNote.StartDate;
                        model.Note = $scope._newNote.Note;
                        model.SportsId = _sportsID;
                        model.InjuryTypeId = $scope._newNote.InjuryTypeId;
                        model.InjuryStatusId = $scope._newNote.InjuryStatusId;
                        model.UserTimezone = global.userTimezoneOffset;

                        if (_isParent)
                        {
                            model.SportsId = _selectedSportsId;
                            model.UserId = _selectedChildUserId;
                        }


                        API.post("/Profile/ChangeUserAvailabilityV2", JSON.stringify(model)).then(function (data) {
                            $scope.$parent.callgetUserInfoFun();
                            global.slideModalShow('#PlayerChangeAvailableStatusSlider', '.page-header', 'S');
                            $('#PlayerChangeAvailableStatusSlider.popupSlide').removeAttr('size');
                        });
                    }
                }
            };

            $scope.$on('playerOpenChangeAvailableStatusSlider', function (evt, data) {
                $scope._userUnavailablePlayerModel = {};
                $scope._userUnavailablePlayerModel = data;

                $scope.availabeUnaviableLbl = "Unavailable Reason";
                $scope.headerText = "Set Unavailable";
                $scope.unavailableLbl = "Unavailable From";
                injuryStatusLookupGet();
                injuryTypeLookupGet();
                AvailableList();
                if ($scope._userUnavailablePlayerModel.AvailableId) {
                    $timeout(function () {
                        $scope.unavailableReasonChange($scope._userUnavailablePlayerModel.AvailableId);
                    }, 1000);
                }
                if ($scope._userUnavailablePlayerModel.FromDate) {
                    $scope._newNote.StartDate = moment.utc($scope._userUnavailablePlayerModel.FromDate).format("MM/DD/YYYY");
                } else {
                    $scope._newNote.StartDate = Today;
                }
                if ($scope._userUnavailablePlayerModel.ToDate) {
                    $scope._newNote.EndDate = moment.utc($scope._userUnavailablePlayerModel.ToDate).format("MM/DD/YYYY");
                } else {
                    var retriveDateFormate = (d.getMonth() + 1) + "/" + (d.getDate() + 1) + "/" + d.getFullYear();
                    var endDatePlusOneDay = moment(retriveDateFormate).format("MM/DD/YYYY");
                    $scope._newNote.EndDate = endDatePlusOneDay;
                }
                if ($scope._userUnavailablePlayerModel.AvailableId) {
                    $scope._newNote.AvailabilityId = $scope._userUnavailablePlayerModel.AvailableId;
                }
                if ($scope._userUnavailablePlayerModel.InjuryStatusId) {
                    $scope._newNote.InjuryStatusId = $scope._userUnavailablePlayerModel.InjuryStatusId;
                }
                if ($scope._userUnavailablePlayerModel.InjuryTypeId) {
                    $scope._newNote.InjuryTypeId = $scope._userUnavailablePlayerModel.InjuryTypeId;
                }
                $scope._newNote.Note = $scope._userUnavailablePlayerModel.Remarks;
                $timeout(function () {
                    global.slideModalShow('#PlayerChangeAvailableStatusSlider', '.page-header', 'S');
                }, 500);

            });

            $scope.PlayerChangeAvailableStatusSliderCloseBtn = function () {
                global.slideModalShow('#PlayerChangeAvailableStatusSlider', '.page-header', 'S');
                $('#PlayerChangeAvailableStatusSlider.popupSlide').removeAttr('size');
            };

        }]);

})();