
(function (module) {
	module.controller('PlayerParentMapCtrl', ['$scope', 'API', '$rootScope', 'PlayerParent', 'dialogService', '$location', '$timeout', function ($scope, API, $rootScope, PlayerParent, dialogService, $location, $timeout) {
		var userTimezone = new Date().getTimezoneOffset() * (-1);

		var path = $location.search();

		$scope._viewModel = {};
		$scope._viewModel.Title = "My Chlids";
		$scope._viewModel.SportTypes = [];
		$scope._viewModel.MappedPlayer = [];
		$scope._viewModel.ListOfChilds = [];
		$scope._saveChildViewModel = {};
		$scope.GetRelationList = [];


		API.get("/Relation/GetWithReceiveNotification").then(function (data) {
			$scope.GetRelationList = data['Data'];
			$scope._saveChildViewModel.RelationId = ($scope.GetRelationList.length > 0) ? $scope.GetRelationList[0].Id : '';
			// setHideShowReceiveNotification();
		});


		var getSportsList = function (isInit) {
			API.get("/SportsType").then(function (data) {
				$scope._viewModel.SportTypes = data;
			});
		};

		var refreshChildsInLocalStorage = function (isReload) {
			API.get("/Parent/GetParentPlayersJson/").then(function (data) {
				if (data && data.Data && data.Data.PLAYERLIST && data.Data.PLAYERLIST.length > 0) {
					var tempChildsNSportJSON = [];
					tempChildsNSportJSON = data.Data.PLAYERLIST;
					// alert(JSON.stringify(tempChildsNSportJSON));
					PlayerParent.setChildsAndSportsInStorage(tempChildsNSportJSON);
					$timeout(function () {
						window.location = baseURL + '/user-pr/#/playerhome/';
						location.reload();
					}, 500);
				}
			});
		};

		var getListOfChilds = function (isRload) {
			$scope._viewModel.ListOfChilds = [];
			API.get("/Parent/GetListParentPlayerMaped/").then(function (data) {
				if (data && data.Data) {
					$scope._viewModel.ListOfChilds = data.Data;
					if (isRload) {
						refreshChildsInLocalStorage(isRload);
					}
				}
			});
		}; getListOfChilds();

		$scope._addChildByParent = function () {
			getSportsList(true);
			$scope._saveChildViewModel.Gender = 'M';
			global.slideModalShow('#AddChildByParentSlider', '.page-header', 'S');
		};

		$scope.AddChildByParentSliderCloseBtn = function () {
			global.slideModalShow('#AddChildByParentSlider', '.page-header', 'S');
			$('#AddChildByParentSlider.popupSlide').attr('size', '');
		};

		$scope.AddChildByParentSliderCompExp = function () {
			global.slideModalMinMax('#AddChildByParentSlider', '.page-header', 'S');
		};

		$scope._saveChildByParend = function () {
			API.post('/Parent/ParentPlayerMap', JSON.stringify($scope._saveChildViewModel)).then(function (data) {
				$scope._saveChildViewModel = {};
				getListOfChilds(true);
				$scope.AddChildByParentSliderCloseBtn();
			});
		};

		$scope.acceptChildRequest = function (item) {
			API.get("/Parent/PlayerParentMapAccept/" + item).then(function (data) {

				refreshChildsInLocalStorage(true);
			});
		};

		$scope.cancelChildByParent = function (item) {
			dialogService.showDialog('Delete Confirmation', 'Do you want to cancel this child?')
				.then(function () {
					API.delete('/Parent/ParentPlayerMapCancel/' + item.MapId).then(function (data) {
						getListOfChilds(true);
					});
				});
		};

		if (path && path.addslider) {
			$timeout(function () {
				$scope._addChildByParent();
			}, 500);
		}

	}]);
})(angular.module('PlayerModuleSPA'));

