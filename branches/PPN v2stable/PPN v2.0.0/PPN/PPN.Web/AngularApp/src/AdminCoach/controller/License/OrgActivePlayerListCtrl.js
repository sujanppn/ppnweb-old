(function (module) {
	module.controller('OrgActivePlayerListCtrl', ['$scope', 'API', '$compile', '$location', '$timeout',
		function ($scope, API, $compile, $location, $timeout) {

			var _orgId = 0;
			if (localStorage._OrgId && localStorage._OrgId !== '0') {
				_orgId = parseInt(localStorage._OrgId);
			}

			var thisParams = {
				TagType: "", //Active, NewActive, Both
				Count: 0
			};
			$scope.sliderTitle = "";

			var isValidConditionsForGrid = function () {
				if (thisParams.TagType === "Active") {
					$scope.sliderTitle = "Active";
					return (thisParams.Count > 0) ? true : false;
				}
				else if (thisParams.TagType === "NewActive") {
					$scope.sliderTitle = "New Active";
					return (thisParams.Count > 0) ? true : false;
				}
				else {
					$scope.sliderTitle = "";
					return false;
				}
			}

			$scope.orgActivePlayersGridOptions = {
				dataSource: {
					transport: {
						read: function (e) {
							if (isValidConditionsForGrid()) {
								API.getWithParams('/License/GetOrgActivePlayerList/' + _orgId + '/' + thisParams.TagType).then(function (data) {
									if (data.Data) {
										e.success(data["Data"]);
									}
									else {
										e.success([]);
									}
								}, function (err) {
									console.log(err);
									e.success([]);
								});
							}
							else {
								e.success([]);
								return;
							}
						}
					},
					pageSize: 100,
					serverPaging: false,
					serverSorting: false
				},
				rowTemplate: kendo.template($("#orgActivePlayersGrid_RowTemplate").html()),
				sortable: true,
				noRecords: true,
				messages: {
					noRecords: "No players"
				},
				pageable: {
					pageSize: 100,
					pageSizes: [20, 50, 100],
					refresh: true,
					messages: {
						itemsPerPage: ""
					}
				},
				columns: [
					{
						title: "Player",
						field: "PlayerName",
						width: "30%"
					}, {
						title: "Activated Date",
						field: "ActivatedDate",
						width: "20%"
					}, {
						title: "Activated By",
						field: "ActivatedBy",
						width: "20%"
					}
				]
			};

			var createOrgActivePlayerGrid = function () {
				var html = '<div class="maingrid" id="orgActivePlayersGrid" options="orgActivePlayersGridOptions" kendo-grid="orgActivePlayersGrid" k-ng-delay="orgActivePlayersGridOptions.dataSource"></div>';

				var elem = $("#orgActivePlayersGridWrap");
				elem.html('').append(html);
				$compile(elem.contents())($scope);
			}

			$scope.$on('ViewOrgActivePlayerList', function (event, params) {

				$timeout(function () {
					global.slideModalShow('#orgActivePlayersSlider', '.page-header', 'M');
				}, 500);

				try {
					thisParams = params;
					createOrgActivePlayerGrid();
				} catch (e) {
					tagType = "";
					console.log(e);
				}
			});

			$scope.orgActivePlayersSliderCompExp = function () {
				global.slideModalMinMax('#orgActivePlayersSlider', '.page-header', 'M');
			}

			$scope.orgActivePlayersSliderCloseBtn = function () {
				global.slideModalShow('#orgActivePlayersSlider', '.page-header', 'M');
			}

		}]);
})(angular.module('AdminCoachModuleSPA'));