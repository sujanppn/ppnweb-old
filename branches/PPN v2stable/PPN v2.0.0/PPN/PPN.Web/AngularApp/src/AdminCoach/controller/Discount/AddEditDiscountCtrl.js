
(function (module) {

	module.controller('AddEditDiscountCtrl', ['$scope', 'API', '$compile', '$window', '$location', '$timeout', '$filter',
		function ($scope, API, $compile, $window, $location, $timeout, $filter) {

			var _orgId = 0;

			if (localStorage._OrgId && localStorage._OrgId !== '0') {
				_orgId = localStorage._OrgId;
			}

			$scope.discount = {};

			//***********Tab for Discount Type****************//

			$scope.DiscountTypeList = [];

			var getDiscountTypeLookup = function (init) {

				var strParm = "OrgDiscountType";

				API.get('/CommonLookup/GetGeneralLookupJSON/' + strParm).then(function (data) {
					$scope.DiscountTypeList = data["ORGDISCOUNTTYPE"];
					if (init) {
						if ($scope.DiscountTypeList && $scope.DiscountTypeList.length > 0) {
							$scope.discount.DiscountTypeId = $scope.DiscountTypeList[0].Id;
						}
					}
				});
			};

			$scope.saveDiscountDetails = function () {
				$scope.discount.OrganizationId = _orgId;

				if ($scope.discount.UsePercentage) {
					$scope.discount.DiscountAmount = 0;
				} else {
					$scope.discount.DiscountPercentage = 0;
				}
				console.log(JSON.stringify($scope.discount));
				API.post('/Discount/OrgDiscountUpdate', $scope.discount).then(function (data) {
					try {
						//$scope.discountsGrid.dataSource.read();                   
						try {
							$scope.$parent.callDiscoutLstGrid();
							$scope.$broadcast('CallDiscoutnGrid');
						} catch (ex) {

						}
						$scope.AddEditDiscountSliderCloseBtn();
					} catch (e) {
						console(e);
					}
				});
			};

			$scope.saveAndContinueDiscountDetails = function () {
				$scope.discount.OrganizationId = _orgId;
				if ($scope.discount.UsePercentage) {
					$scope.discount.DiscountAmount = 0;
				} else {
					$scope.discount.DiscountPercentage = 0;
				}
				console.log(JSON.stringify($scope.discount));
				API.post('/Discount/OrgDiscountUpdate', $scope.discount).then(function (data) {
					try {
						//$scope.discountsGrid.dataSource.read();

						try {
							$scope.$parent.callDiscoutLstGrid();
							$scope.$broadcast('CallDiscoutnGrid');
						} catch (ex) {

						}
						$scope.discount.DiscountId = data.Data;
						$scope.isAdd = false;
					} catch (e) {
						console(e);
					}
				});
			};

			$scope.EventInfoReadOnlySliderCloseBtn = function () {
				global.slideModalShow('#EventInfoReadOnlySlider', '.page-header', 'S');
			};
			$scope.EventInfoReadOnlySliderCompExp = function () {

				global.slideModalMinMax('#EventInfoReadOnlySlider', '.page-header');
			};


			$scope.AddEditDiscountSliderCloseBtn = function () {
				try {
					$scope.$parent.callDiscoutLstGrid();
					$scope.$broadcast('CallDiscoutnGrid');
				} catch (ex) {

				}
				// $scope.discountsGrid.dataSource.read();
				global.slideModalShow('#AddEditDiscountSlider', '.page-header', 'M');
				$('#AddEditDiscountSlider.popupSlide').removeAttr('size');
			};
			$scope.AddEditDiscountSliderCompExp = function () {
				global.slideModalMinMax('#AddEditDiscountSlider', '.page-header');
			};

			$scope.isAdd = false;
			$scope.addDiscountDetails = function () {
				$(".thisTab").hide();
				$(".thisTabDiscountInfo").show();
				$('.current').removeClass('current');
				$('.clickhereTabDiscountInfo').addClass('current');

				$scope.isAdd = true;
				$scope.addTitle = "Add discount details";
				$scope.discount = {};
				$scope.discount.RequiresCouponCode = true;
				getDiscountTypeLookup(true);
				$scope.nameOfDiscount = '';
				global.slideModalShow('#AddEditDiscountSlider', '.page-header', 'M');
			};
			$scope.editDiscountDetails = function (item) {
				$('.clickhereTabUsageHistory').removeClass('current');
				$(".thisTabUsageHistory").hide();
				$('.clickhereTabAppliedToEvent').removeClass('current');
				$(".thisTabAppliedToEvent").hide();

				$('.clickhereTabDiscountInfo').addClass('current');
				$(".thisTabDiscountInfo").show();

				$scope.addTitle = "";
				$scope.isAdd = false;
				$scope.nameOfDiscount = item.DiscountName;
				$scope.discount = {};
				getDiscountTypeLookup(false);
				$scope.discount = item;
				$scope.discount.EffectiveDate = moment.utc($scope.discount.EffectiveDate.toString()).format('MM/DD/YYYY h:mm A');

				if ($scope.discount && $scope.discount.EffectiveToDate) {
					$scope.discount.EffectiveToDate = moment.utc($scope.discount.EffectiveToDate.toString()).format('MM/DD/YYYY h:mm A');
				}

				global.slideModalShow('#AddEditDiscountSlider', '.page-header', 'M');

			};

			$scope.$on('callAddFunctionOfAddEditDiscountCtrl', function (event, data) {
				$scope.addDiscountDetails();
			});

			$scope.$on('callEditFunctionOfAddEditDiscountCtrl', function (event, data) {
				$scope.editDiscountDetails(data.DiscountData);
			});



			//*********** End Tab for Discount Type****************//

			//***********Applied to event****************//

			setTimeout(function () {

				$scope.appliedToEventGridOptions = {
					dataSource: {
						schema: {
							data: function (data) {
								return data["DiscountEventsList"] || [];
							},
							total: function (data) {
								return data["Pagination"].TotalRecords || 0;
							}
						},
						transport: {
							read: function (e) {

								var dir = "asc";
								var field = "";
								if (e.data.sort != undefined && e.data.sort[0] != undefined) {
									field = e.data.sort[0].field;
									dir = e.data.sort[0].dir;
								}

								var filterOptions = {
									DiscountId: $scope.discount.DiscountId,
									PageNumber: e.data.page,
									PageSize: e.data.pageSize,
								};

								if ($scope.discount.DiscountId) {

									API.getWithParams('/Discount/DiscountAppliedToEvent', filterOptions, true).then(function (data) {

										if (data !== undefined && data !== null) {
											e.success(data["Data"]);
											// e.success({ "Pagination": { TotalRecords: 0 }, "DiscountEventsList": [] });
										}
										else {
											e.success({ "Pagination": { TotalRecords: 0 }, "DiscountEventsList": [] });
										}

									}, function (err) {
										console.log(err);
										e.success({ "Pagination": { TotalRecords: 0 }, "DiscountEventsList": [] });
									});
								} else {
									e.success({ "Pagination": { TotalRecords: 0 }, "DiscountEventsList": [] });
								}
							}
						},
						pageSize: 25,
						serverPaging: true,
						serverSorting: true
					},
					rowTemplate: kendo.template($("#appliedToEventGridOptionsRowTemplate").html()),
					sortable: true,
					pageable: {
						pageSize: 25,
						pageSizes: [25, 50, 75, 100],
						refresh: true,
						messages: {
							itemsPerPage: ""
						}
					},
					columns: [
						{
							title: "Event Title",
							field: "EventTitle",
							width: 100

						}, {
							title: "Location",
							field: "Location",
							width: 100
						},
						{
							title: "Date",
							field: "StartDateWithTimeZone",
							width: 100
						},
						{
							title: "FeeAmount",
							field: "FeeAmount",
							width: 100
						},

					]
				};

			}, 1000);

			$scope.callAppliedToEventGrid = function () {

				try {
					$("#appliedToEventGridId").data("kendoGrid").dataSource.read();
				} catch (ex) {
					console.log(ex);
				}
			};

			$scope.showEventInfo = function (eventInfo) {
				$scope.eventInfo = {};
				$scope.eventInfo.EventTitle = eventInfo.EventTitle; // for slider titile;
				$scope.$broadcast('callJoinEventDetailsCtrl', { EventMetaId: eventInfo.EventMetaId, EventTitle: eventInfo.EventTitle });
				global.slideModalShow('#EventInfoReadOnlySlider', '.page-header', 'S');
				setTimeout(function () {
					//$('.append-from .event-info-partial-detail .profile-general-info').appendTo('#append-div');              
					$('.append-from .main-content').appendTo('#append-div');
				}, 100);
			};

			//*********** End Applied to event****************//



			//*********************Usage History Event Tab**************//

			setTimeout(function () {
				$scope.UsageHistoryGridOptions = {
					dataSource: {
						schema: {
							data: function (data) {
								return data["DiscountUsageHistory"] || [];
							},
							total: function (data) {
								if (data["Pagination"]) {
									return data["Pagination"].TotalRecords || 0;
								} else {
									return 0;
								}

							}
						},
						transport: {
							read: function (e) {

								var dir = "asc";
								var field = "";
								if (e.data.sort != undefined && e.data.sort[0] != undefined) {
									field = e.data.sort[0].field;
									dir = e.data.sort[0].dir;
								}

								var filterOptions = {
									DiscountId: $scope.discount.DiscountId,
									PageNumber: e.data.page,
									PageSize: e.data.pageSize,
								};
								if ($scope.discount.DiscountId) {
									API.getWithParams('/Discount/DiscountUsageHistory', filterOptions, true).then(function (data) {

										if (data !== undefined && data !== null) {
											e.success(data["Data"]);

										}
										else {
											e.success({ "Pagination": { TotalRecords: 0 }, "DiscountUsageHistory": [] });
										}

									}, function (err) {
										console.log(err);
										e.success({ "Pagination": { TotalRecords: 0 }, "DiscountUsageHistory": [] });
									});
								} else {
									e.success({ "Pagination": { TotalRecords: 0 }, "DiscountUsageHistory": [] });
								}

							}
						},
						pageSize: 25,
						serverPaging: true,
						serverSorting: true
					},
					rowTemplate: kendo.template($("#UsageHistoryGridTemplate").html()),
					sortable: true,
					pageable: {
						pageSize: 25,
						pageSizes: [25, 50, 75, 100],
						refresh: true,
						messages: {
							itemsPerPage: ""
						}
					},
					columns: [
						{
							title: "Name",
							field: "PaidByName",
							width: 100

						}, {
							title: "Event",
							field: "EventTitle",
							width: 100
						},
						{
							title: "Location",
							field: "Location",
							width: 100
						},
						{
							title: "Date",
							field: "StartDateWithTimeZone",
							width: 100
						},
						{
							title: "Fee Amount",
							field: "FeeAmount",
							width: 100
						},
						{
							title: "Discount Amount",
							field: "DiscountAmount",
							width: 100
						}

					]
				};

			}, 1000);

			$scope.callUsesHistoryGrid = function () {
				try {
					$("#UsageHistoryGridId").data("kendoGrid").dataSource.read();
				} catch (ex) {
					console.log(ex);
				}
			};

			//********************* End Usage History Event Tab**************//

			global.sliderResize();

		}]);

})(angular.module('AdminCoachModuleSPA'));
