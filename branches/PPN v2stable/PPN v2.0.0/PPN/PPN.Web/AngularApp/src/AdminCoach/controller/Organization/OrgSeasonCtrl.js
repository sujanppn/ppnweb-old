

(function (module) {

    angular.module('AdminCoachModuleSPA').controller('OrgSeasonCtrl', ['$scope', 'API', '$timeout', function ($scope, API, $timeout) {

        window.document.title = "Organization Seasons"

        $scope._season = {};
        $scope._seasonList = [];
        var _orgId = 0;
        if (localStorage['_OrgId']) {
            _orgId = localStorage['_OrgId'];
        }

        $scope.orgSeasonGridOptions = {
            dataSource: {
                schema: {
                    data: function (data) {
                        return data["Seasons"] || [];
                    },
                    total: function (data) {
                        return (data["Pagination"]) ? data["Pagination"].TotalRecords : 0;
                    }
                },
                transport: {
                    read: function (e) {

                        var dir = "desc";
                        var field = "SeasonStartDate";

                        if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                            field = e.data.sort[0].field;
                            dir = e.data.sort[0].dir;
                        }
                        var params = {
                            Page: e.data.page,
                            PageSize: e.data.pageSize,
                            Id: _orgId,
                            Dir: dir,
                            Field: field,
                            Type:'CURRENT'
                        };
                        API.getWithParams('/organization/getorgseason', params).then(function (data) {
                            e.success(data.Data);
                        });

                    }
                },
                pageSize: 20,
                serverPaging: true,
                serverSorting: true
            },
            pageable: {
                pageSize: 20,
                pageSizes: [20, 50, 100],
                refresh: true,
                messages: {
                    itemsPerPage: ""
                }
            },
            sortable: true,
            groupable: false,
            pageSize: 20,
            columns: [
                { field: "SeasonName", title: "Season Name", width: 200 },
                { field: "SeasonStartDate", title: "Season Start", width: 120 },
                { field: "SeasonEndDate", title: "Season End", width: 120 },
                { field: "RegisterStartDate", title: "Register Start", width: 120 },
                { field: "RegisterEndDate", title: "Register End", width: 120 },
                //{ field: "SeasonState", title: "Season State", width: "10%" },
                { field: "IsActive", title: "Active", width: 80 },
                { field: "", title: "Actions", width: 80 }
            ],
            rowTemplate: kendo.template($('#orgSeasonRowTemplate').html())
        };



        setTimeout(function () {

            $scope.orgSeasonPastGridOptions = {
                dataSource: {
                    schema: {
                        data: function (data) {
                            return data["Seasons"] || [];
                        },
                        total: function (data) {
                            return (data["Pagination"]) ? data["Pagination"].TotalRecords : 0;
                        }
                    },
                    transport: {
                        read: function (e) {

                            var dir = "desc";
                            var field = "SeasonStartDate";

                            if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                                field = e.data.sort[0].field;
                                dir = e.data.sort[0].dir;
                            }
                            var params = {
                                Page: e.data.page,
                                PageSize: e.data.pageSize,
                                Id: _orgId,
                                Dir: dir,
                                Field: field,
                                Type: 'PAST'
                            };
                            // alert(JSON.stringify(params));
                            API.getWithParams('/organization/getorgseason', params).then(function (data) {
                                e.success(data.Data);
                            });

                        }
                    },
                    pageSize: 20,
                    serverPaging: true,
                    serverSorting: true
                },
                pageable: {
                    pageSize: 20,
                    pageSizes: [20, 50, 100],
                    refresh: true,
                    messages: {
                        itemsPerPage: ""
                    }
                },
                sortable: true,
                groupable: false,
                pageSize: 20,
                columns: [
                    { field: "SeasonName", title: "Season Name", width: 200 },
                    { field: "SeasonStartDate", title: "Season Start", width: 120 },
                    { field: "SeasonEndDate", title: "Season End", width: 120 },
                    { field: "RegisterStartDate", title: "Register Start", width: 120 },
                    { field: "RegisterEndDate", title: "Register End", width: 120 },
                    //{ field: "SeasonState", title: "Season State", width: "10%" },
                    { field: "IsActive", title: "Active", width: 80 },
                    { field: "", title: "Actions", width: 80 }
                ],
                rowTemplate: kendo.template($('#orgSeasonPastRowTemplate').html())
            };
        })



        var getSeasonList = function () {
            $scope.orgSeasonGrid.dataSource.read();
        };

        $scope._addSeason = function () {
            $scope._season = {
                OrganizationId: _orgId,
                SeasonId: 0,
                SeasonName: '',
                SeasonColor: '#000000',
                SeasonStartDate: moment().add(1, 'month').format('MM/DD/YYYY'),
                SeasonEndDate: moment().add(4, 'month').format('MM/DD/YYYY'),
                RegisterStartDate: moment().format('MM/DD/YYYY'),
                RegisterEndDate: moment().add(1, 'month').format('MM/DD/YYYY'),
                SeasonState: 'current',
                IsActive: true
            };
            $scope.orgSeasonTitle = 'Add Season Information';
            global.slideModalShow('#OrgSeasonSlider', '.page-header', 'S');
        };

        $scope.OrgSeasonSliderCloseBtn = function () {
            global.slideModalShow('#OrgSeasonSlider', '.page-header', 'S');
            $('#OrgSeasonSlider.popupSlide').attr('size', '');
        }

        $scope.OrgSeasonSliderCompExp = function () {
            global.slideModalMinMax('#OrgSeasonSlider', '.page-header', 'S');
        }

        $scope._editSeason = function (season) {
            $scope._season = {};
            if (!season.SeasonColor) {
                season.SeasonColor = '#000000';
            }
            angular.copy(season, $scope._season);
            $scope.orgSeasonTitle = 'Edit Season Information';
            global.slideModalShow('#OrgSeasonSlider', '.page-header', 'S');
        };

        $scope._saveSeason = function () {

            var objSeason = {
                OrganizationId: $scope._season.OrganizationId,
                SeasonId: $scope._season.SeasonId,
                SeasonName: $scope._season.SeasonName,
                SeasonColor: $scope._season.SeasonColor,
                SeasonStartDate: $scope._season.SeasonStartDate,
                SeasonEndDate: $scope._season.SeasonEndDate,
                RegisterStartDate: $scope._season.RegisterStartDate,
                RegisterEndDate: $scope._season.RegisterEndDate,
                SeasonState: ($scope._season.SeasonState) ? $scope._season.SeasonState : 'current',
                IsActive: $scope._season.IsActive
            };

            //if (!objSeason.SeasonId && moment(objSeason.SeasonStartDate).isBefore(moment().format('MM/DD/YYYY'))) {
            //    alert('You cannot create past season. Season start date cannot be less than today\'s date');
            //    return;
            //}

            var updateSeasonStorage = function () {
                API.get('/organization/GetCurrentUserRoles').then(function (data) {

                    if (data.Data && data.Data['ROLELIST']) {
                        localStorage['_Roles'] = JSON.stringify(data.Data);

                        // For the first time season save of selected organization
                        if (_orgId && _orgId !== '0') {
                            if (!localStorage._OrgSeasonId || localStorage._OrgSeasonId === '0') {
                                var org = global.getMatchedPropertyByProperty(data.Data['ROLELIST'], 'OrganizationId', _orgId, null);
                                if (org !== null && org.OrgSeasons.length > 0) {
                                    localStorage['_OrgSeasonId'] = org.OrgSeasons[0].SeasonId;
                                }
                                else {
                                    localStorage['_OrgSeasonId'] = '';
                                }
                            }
                        }
                    }

                    $timeout(function () {
                        location.reload();
                    }, 500);

                });
            }

            var updateSeason = function () {
                API.post('/organization/saveorgseason', JSON.stringify(objSeason)).then(function (data) {
                    $scope._season = {};

                    if (objSeason.SeasonId == localStorage._OrgSeasonId) {
                        localStorage._OrgSeasonId = "";
                    }
                    //getSeasonList();
                    global.slideModalShow('#OrgSeasonSlider', '.page-header', 'S');
                    $('#OrgSeasonSlider.popupSlide').attr('size', '');

                    updateSeasonStorage();

                });
            }

            var warningMsg = '';
            if (!objSeason.SeasonId && moment(objSeason.SeasonStartDate).isBefore(moment().format('MM/DD/YYYY'))) {
                warningMsg = ' Season start date is less than today\'s date.';
            }

            if (objSeason.SeasonId > 0) {
               
                if (confirm("Are you sure? Changing season details will effect its related teams." + warningMsg)) {
                    updateSeason();
                }
            }
            else {
                updateSeason();
            }

        };

        $scope._deleteSeason = function (seasonId) {
            if (confirm('Do you want to delete?')) {
                API.delete('/organization/deleteorgseason/' + _orgId + '/' + seasonId).then(function (data) {
                    getSeasonList();
                });
            }
        };


        global.sliderResize();

    }]);

})(angular.module('AdminCoachModuleSPA'));