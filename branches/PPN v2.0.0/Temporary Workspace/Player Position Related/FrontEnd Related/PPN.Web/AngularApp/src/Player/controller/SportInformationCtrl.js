

(function (module) {

    module.controller('SportInformationCtrl', ['$scope', 'API', 'localStorageService', 'PlayerParent', '$timeout', function ($scope, API, localStorageService, PlayerParent, $timeout) {

        var _sportsID = 0;
        $scope._sportsName = '';
        if (localStorage['_SelectedSportsId'] && localStorage['_SelectedSportsId'] !== '0') {
            _sportsID = localStorage['_SelectedSportsId'];
            $scope._sportsName = localStorage['_SelectedSportsName'].toLowerCase();
        }
        $scope._newSports = {};
        $scope._defaultSportName = "";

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

        //Look-ups for sports info form
        $scope.hitterOptions = [];
        $scope.sportPositionOptions = [];
        $scope.sportPositionOptionsSecondary = [];

        $scope.draftPositionList = [];
        $scope.dominantSideList = [];
        $scope.sportsList = [];
        var allActiveSportsLookup = [];

        $scope.showHideHitterType = false;

        var resetSportsInfo = function () {
            $scope._newSports = {
                PlayerPositionIds: [],
                PlayerPositionIdsSecondary: [],
                HitterTypeIds: [],
                SportId: _sportsID,
                DraftYear: '',
                DraftPosition: '',
                DraftLeague: '',
                Biography: '',
                DraftTeam: '',
                PlayerDominantSides: [],
                PreferredJerseyNumber: '',
                UserType: ''
            };

            $scope.hitterOptions = [];
            $scope.sportPositionOptions = [];
            $scope.sportPositionOptionsSecondary = [];
            $scope.draftPositionList = [];
            $scope.dominantSideList = [];
            $scope.showHideHitterType = false;
        };
        resetSportsInfo();

        var getSportsInfo = function () {

            var url = "/Profile/getsportsinfo/" + _sportsID + "/" + 0;

            if (_isParent) {
                url = "/Profile/getsportsinfo/" + _selectedSportsId + "/" + _selectedChildUserId;
            }

            API.get(url).then(function (data) {
                data = data.Data;

                if (data.Biography == null) {
                    data.Biography = '';
                }
                if (data.DraftYear == 0) {
                    data.DraftYear = '';
                }
                $scope.sportsInfoList = [];
                if (data !== null) {
                    $scope.sportsInfoList.push(data);
                }

                $scope.$emit('UpdatePlayerDominantSides', data.PlayerDominantSides);

            });
        };

        if (_sportsID) {
            getSportsInfo();
        }

        var getSportsList = function () {
            API.get("/SportsType").then(function (data) {
                if (data) {
                    angular.copy(data, allActiveSportsLookup);
                    var tempSportsList = [];
                    try {
                        if (_isParent)
                        {
                            tempSportsList = JSON.parse(localStorage._SportsList);
                        } else {
                            tempSportsList = JSON.parse(localStorage._PlayerSports);
                        }
                        var idx = -1;
                        for (var i = 0; i < tempSportsList.length; i++) {
                            idx = global.getMatchedIndexByObject(data, 'Id', tempSportsList[i].SportsId);
                            if (idx > -1) {
                                data.splice(idx, 1);
                            }
                        }
                    } catch (e) {
                        console.log(e);
                    }
                    $scope.sportsList = data;
                }
            });
        };
        getSportsList();

        var getSportPositionOptions = function (isEdit) {
            API.get("/SportsType/GetSportPositions/" + $scope._newSports.SportId, false).then(function (data) {
                if (data) {
                    $scope.sportPositionOptions = global.addItemIsCheckedAndReturnList(data);
                    $scope.draftPositionList = data;
                    if (isEdit) {
                        $scope.sportPositionOptions = global.comapreListWithMapperAndReturnList($scope.sportPositionOptions, $scope._newSports.PlayerPositionIds);
                    }
                }
            });
        };

        var getSportPositionOptionsSecondary = function (isEdit) {
            API.get("/SportsType/GetSportPositions/" + $scope._newSports.SportId, false).then(function (data) {
                if (data) {
                    $scope.sportPositionOptionsSecondary = global.addItemIsCheckedAndReturnList(data);

                    $scope.draftPositionList = data;
                    if (isEdit) {
                        $scope.sportPositionOptimonsSecondary = global.comapreListWithMapperAndReturnList($scope.sportPositionOptionsSecondary, $scope._newSports.PlayerPositionIdsSecondary);
                    }
                }
            });
        };

        var getHitterOptions = function (isEdit) {
            API.get("/HitterType").then(function (data) {
                if (data) {
                    $scope.hitterOptions = global.addItemIsCheckedAndReturnList(data);
                    if (isEdit) {
                        $scope.hitterOptions = global.comapreListWithMapperAndReturnList($scope.hitterOptions, $scope._newSports.HitterTypeIds);
                    }
                }
            });
        };

        var getDominantSideList = function (isInit) {
            var url = "/Profile/GetDominantPlaces/" + $scope._newSports.SportId;

            if (_isParent)
                url = "/Profile/GetDominantPlaces/" + $scope._newSports.SportId + '/' + _selectedChildUserId;
            API.get(url, false).then(function (data) {

                if (data && data['Data']) {
                    $scope.dominantSideList = data['Data'];
                    if (isInit) {
                        var len = data.length;
                        for (var i = 0; i < len; i++) {
                            if (!$scope.dominantSideList[i].DominantType) {
                                $scope.dominantSideList[i].DominantType = 'R';
                            }
                        }
                    }
                }
            });
        };

        $scope.onSportsChange = function (isEdit) {
            isEdit = isEdit || false;

            if (!$scope._newSports.SportId || $scope._newSports.SportId === '0') {
                $scope.showHideHitterType = true;
                return;
            }

            var sportsName = global.getMatchedPropertyByProperty(allActiveSportsLookup, 'Id', $scope._newSports.SportId, 'Value');
            if (sportsName === 'Baseball' || sportsName === 'baseball') {
                $scope.showHideHitterType = true;
                getHitterOptions(isEdit);
            }
            else {
                $scope.showHideHitterType = false;
            };

            getDominantSideList(true); //getDominantSideList(!isEdit);
            getSportPositionOptions(isEdit);
            getSportPositionOptionsSecondary(isEdit);
        };

        $scope.addNewSports = function () {
            resetSportsInfo();
            getSportPositionOptions(false);
            getSportPositionOptionsSecondary(false);
            $scope.sliderTitle = "Add";
            global.slideModalShow('#SportInformationSlider', '.page-header', 'M');
        };

        $scope.$on('newSportsSetup', function (event, sportsId) {
            try {
                $scope.addNewSports();
                if (sportsId) {
                    var sportsName = global.getMatchedPropertyByProperty(allActiveSportsLookup, 'Id', sportsId, 'Value');
                    $scope._defaultSportName = " For " + sportsName;
                    _sportsID = sportsId;
                    $scope._newSports.SportId = sportsId;
                }
                else {
                    $scope._defaultSportName = "";
                }
            } catch (ex) { console.log(e); }
        });

        $scope._editSportsInfo = function (sportsInfo) {
            $scope.sliderTitle = "Edit";
            resetSportsInfo();

            angular.copy(sportsInfo, $scope._newSports);

            $scope._newSports.SportId = _sportsID;
            $scope._newSports.UserType = $scope._userType;

            if ($scope._newSports.DraftYear == 0) {
                $scope._newSports.DraftYear = '';
            }
            if (!!$scope._newSports.PreferredJerseyNumber) {
                $scope._newSports.PreferredJerseyNumber = parseInt($scope._newSports.PreferredJerseyNumber);
            }
            $scope.onSportsChange(true);
            global.slideModalShow('#SportInformationSlider', '.page-header', 'L');
        }

        $scope._deleteSportsInfo = function (sportsId) {
            return;
            if (confirm('Do you want to delete?')) {
                API.delete("/Profile/DelSportsInfo/" + sportsId).then(function (data) {
                    getSportsInfo();
                });
            }
        };


        var refreshChildsInLocalStorage = function () {
            API.get("/Parent/GetParentPlayersJson/").then(function (data) {
               // console.log(JSON.stringify(data));
                if (data && data.Data && data.Data.PLAYERLIST && data.Data.PLAYERLIST.length > 0) {
                    var tempChildsNSportJSON = [];
                    tempChildsNSportJSON = data.Data.PLAYERLIST;
                    // alert(JSON.stringify(tempChildsNSportJSON));
                    PlayerParent.setChildsListAndSportsListInStorage(tempChildsNSportJSON);
                    $timeout(function () {
                        //window.location = baseURL + '/user-pr/#/playerhome/';
                        location.reload();
                    }, 500);
                }
            });
        };


        var getPlayerSportsInfo = function () {
            var url = '/Profile/GetPlayerSportsJson';
            if (_isParent)
                url = '/Profile/GetPlayerSportsJson' + '?userId=' + _selectedChildUserId;

            API.get(url).then(function (data) {
                if (data && data.Data) {
                    try {
                        if (_isParent) {
                            refreshChildsInLocalStorage();
                        } else {
                            localStorage._PlayerSports = JSON.stringify(data.Data.SportsList);
                            global.setSportsStorage();
                            location.reload();
                        }
                    } catch (e) {
                        localStorage._PlayerSports = '';
                    }
                }
            });
        };

        $scope.saveSportInfo = function () {

            $scope._newSports.PlayerDominantSides = [];
            angular.forEach($scope.dominantSideList, function (data, key) {
                $scope._newSports.PlayerDominantSides.push(data);
            });

            if ($scope._newSports.DraftPosition == -1 || $scope._newSports.DraftPosition == 0) {
                $scope._newSports.DraftPosition = null;
            };

            if ($scope._newSports.DraftYear == 0 || $scope._newSports.DraftPosition == '') {
                $scope._newSports.DraftYear = null;
            };

            $scope._newSports.HitterTypeIds = [];
            $scope._newSports.HitterTypeNames = [];

            if ($scope.showHideHitterType === true) {
                $scope._newSports.HitterTypeIds = global.getListWithIdsByCheckIsCheckedTrue($scope.hitterOptions);
            }

            $scope._newSports.PlayerPositionIds = [];
            $scope._newSports.PlayerPositionIdsSecondary = [];

            $scope._newSports.PlayerPositionNames = [];
            $scope._newSports.PlayerPositionIds = global.getListWithIdsByCheckIsCheckedTrue($scope.sportPositionOptions);
            $scope._newSports.PlayerPositionIdsSecondary = global.getListWithIdsByCheckIsCheckedTrue($scope.sportPositionOptionsSecondary);

            if (!$scope._newSports.PreferredJerseyNumber) {
                $scope._newSports.PreferredJerseyNumber = '';
            }
            if (_isParent)
                $scope._newSports.UserId = _selectedChildUserId;

            API.post("/Profile/savesportsinfo", JSON.stringify($scope._newSports)).then(function (data) {

                if ($scope.sliderTitle == "Add") {
                    getPlayerSportsInfo();
                }
                else {
                    resetSportsInfo();
                    getSportsInfo();
                    global.slideModalShow('#SportInformationSlider', '.page-header');
                    $('#SportInformationSlider.popupSlide').removeAttr('size');
                }

            });
        }

        $scope.SportInformationSliderCloseBtn = function () {
            global.slideModalShow('#SportInformationSlider', '.page-header');
            $('#SportInformationSlider.popupSlide').removeAttr('size');
        };

        $scope.SportInformationSliderCompExp = function () {
            global.slideModalMinMax('#SportInformationSlider', '.page-header');
        };

        $(window).resize(function () {
            var winHeight = $(window).height(),
                winWidth = $(window).width(),
                slideWidth;
            $('.popupSlide').each(function (elem) {
                size = $(this).attr('size');
                if (size == 'L') {
                    slideWidth = '95%';
                } else if (size == 'M') {
                    slideWidth = '75%';
                } else {
                    slideWidth = '50%';
                }

                if ($(this).find('.expandcompress i.fa').hasClass('fa-expand')) {
                    $(this).css({ 'width': slideWidth, 'height': winHeight });
                    $(this).find('.popupSlideBody').css({ 'height': winHeight, 'width': 100 + '%' });
                } else {
                    $(this).css({ 'width': winWidth, 'height': winHeight });
                    $(this).find('.popupSlideBody').css({ 'width': winWidth, 'height': winHeight });
                }
            });


        });
    }]);

})(angular.module('PlayerModuleSPA'));