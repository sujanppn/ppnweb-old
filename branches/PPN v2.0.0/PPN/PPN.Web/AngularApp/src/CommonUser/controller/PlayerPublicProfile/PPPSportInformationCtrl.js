(function (module) {
	module.controller('PPPSportInformationCtrl', ['$scope', 'API', function ($scope, API) {

		var _orgId = 0;
		if (localStorage._OrgId > 0 && localStorage._OrgId != undefined) {
			_orgId = localStorage._OrgId;
		}

		var _sportsID = 0;
		$scope._sportsName = '';

		if (localStorage._UserType == 'Coach') {
			$scope.isCoach = true;
			if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
				_sportsID = parseInt(localStorage._OrgSportsId);
				$scope._sportsName = localStorage._OrgSportsName;
			}
		}
		else if (localStorage._UserType == 'Player') {
			if (localStorage._SelectedSportsId && localStorage._SelectedSportsId !== '0') {
				_sportsID = localStorage._SelectedSportsId;
				$scope._sportsName = localStorage._SelectedSportsName.toLowerCase();
			}
		}

		$scope._newSports = {};
		$scope._defaultSportName = "";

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
				UserId: 0,
                OrgId: _orgId,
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
			$scope.requestedUserId = '';
			$scope.requestedUserId = $scope.$parent.currentPlayerId;
			API.get("/Profile/getsportsinfo/" + _sportsID + "/" + $scope.requestedUserId).then(function (data) {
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

		var getSportsList = function () {
			//API.get("/SportsType").then(function (data) {
			//    if (data) {

			//        angular.copy(data, allActiveSportsLookup);

			//        var tempSportsList = [];
			//        try {
			//            tempSportsList = JSON.parse(localStorage._PlayerSports);
			//            var idx = -1;
			//            for (var i = 0; i < tempSportsList.length; i++) {
			//                idx = global.getMatchedIndexByObject(data, 'Id', tempSportsList[i].SportsId);
			//                if (idx > -1) {
			//                    data.splice(idx, 1);
			//                }
			//            }
			//        } catch (e) {
			//            console.log(e);
			//        }
			//        $scope.sportsList = data;
			//    }
			//});
		};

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
			API.get("/Profile/GetDominantPlacesByUserId/" + $scope._newSports.SportId + "/" + $scope.requestedUserId, false).then(function (data) {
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
			//  var sportsName = global.getMatchedPropertyByProperty(allActiveSportsLookup, 'Id', $scope._newSports.SportId, 'Value');
			var sportsName = $scope._sportsName;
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
			} catch (ex) { console.log(ex); }
		});

		$scope._editSportsInfo = function (sportsInfo) {
			$scope.sliderTitle = "Edit";
			resetSportsInfo();

			angular.copy(sportsInfo, $scope._newSports);

            $scope._newSports.SportId = _sportsID;
            $scope._newSports.UserType = localStorage._UserType;

			if ($scope._newSports.DraftYear == 0) {
				$scope._newSports.DraftYear = '';
            }

            if (!!$scope._newSports.PreferredJerseyNumber) {
                $scope._newSports.PreferredJerseyNumber = parseInt($scope._newSports.PreferredJerseyNumber);
            }
			$scope.onSportsChange(true);
			global.slideModalShow('#SportInformationSlider', '.page-header', 'L');
			$('#SportInformationSlider').appendTo($('#SportsInfoAppendId'));
		}

		$scope._deleteSportsInfo = function (sportsId) {
			return;
			if (confirm('Do you want to delete?')) {
				API.delete("/Profile/DelSportsInfo/" + sportsId).then(function (data) {
					getSportsInfo();
				});
			}
		};

		var getPlayerSportsInfo = function () {
			API.get('/Profile/GetPlayerSportsJson').then(function (data) {
				if (data && data.Data) {
					try {
						localStorage._PlayerSports = JSON.stringify(data.Data.SportsList);
						global.setSportsStorage();
						location.reload();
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
			$scope._newSports.UserId = $scope.requestedUserId;
			$scope._newSports.OrgId = _orgId;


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

		$scope.SprotsInfoInit = function () {
			getSportsList();
			if (_sportsID) {
				getSportsInfo();
			}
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

})(angular.module('PlayerPublicProfileModule'));