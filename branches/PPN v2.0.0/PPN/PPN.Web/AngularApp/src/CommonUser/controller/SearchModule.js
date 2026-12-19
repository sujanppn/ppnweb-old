
(function (module) {

    module.controller('SearchCommonCtrl', ['$scope', '$compile', 'API', '$http', '$window', '$timeout', function ($scope, $compile, API, $http, $window, $timeout) {

        /*============General Section===========*/
        $window.document.title = "Search";

        var _orgId = 0;

        if (localStorage._OrgId && localStorage._OrgId !== '0') {
            _orgId = parseInt(localStorage._OrgId);
        }
        //alert('worked');
     
        $scope.defaultUserImage = baseURL + "/Content/assets/images/ppn/user.jpg";
        $scope.defaulOrgImage = baseURL + '/Content/images/dummy-org-img.jpg';

        $scope._search = {
            Name: '',
            PlayerSearch: '',
            CoachSearch: '',
        };

        $scope.isShowSearchGrid = false;

        $scope.searchGridOptions = {
            dataSource: {
                schema: {
                    data: function (data) {
                        return data["SearchOutputModels"] || [];
                    },
                    total: function (data) {
                        try {
                            return data["Pagination"].TotalRecords || 0;
                        } catch (e) {

                            return 0;
                        }
                    }
                },
                transport: {
                    read: function (e) {

                        var filterOptions = {
                            OrganizationId: _orgId,
                            Name: $scope._search.Name,
                            PageNumber: e.data.page,
                            PageSize: e.data.pageSize,
                            ShowAll: 0,
                            PlayerSearch: '',
                            CoachSearch: '',

                        };

                        if (filterOptions.Name && filterOptions.Name != null && filterOptions.Name != '' && typeof filterOptions.Name != 'undefined') {
                            API.getWithParams('/organization/SearchOrg_Player_Coach', filterOptions).then(function (data) {
                              //  alert(JSON.stringify(data));
                                if (data !== undefined && data !== null) {
                                    $scope.isShowSearchGrid = true;
                                    e.success(data["Data"]);
                                }
                                else {

                                    e.success([{ SearchOutputModels: [], Pagination: { TotalRecords: 0 } }]);
                                }

                            }, function (err) {

                                e.success([{ SearchOutputModels: [], Pagination: { TotalRecords: 0 } }]);
                            });
                        } else {

                            e.success([{ SearchOutputModels: [], Pagination: { TotalRecords: 0 } }]);
                        }


                    }
                },
                pageSize: 10,
                serverPaging: true,
                serverSorting: false
            },
            rowTemplate: kendo.template($("#searchGridRowTemplate").html()),
            sortable: true,
            //noRecords: true,
            pageable: {
                pageSize: 10,
                pageSizes: [10, 25, 50],
                refresh: true,
            },
            columns: [

                  {
                      title: "Image",
                      field: "Image",
                      width: "15px"
                  },
               {
                   title: "Name",
                   field: "Name",
                   width: "15%"
               },

            {
                title: "Type",
                field: "Type",
                width: "30px"
            }

            //{
            //    title: "Status",
            //    field: "Status",
            //    width: "15%"
            //}

            ]
        };

        $scope.textSearch = function () {
            
            try { $scope.searchGrid.dataSource.read(); } catch (ex) {
                console.log(ex);
            }
        };

        $scope._invite = {
            InviteId: '',
            OrganizationId: '',
            TeamCode: '',
            InviteeEmail: [],
            UserId: '',
            //MemberTypeId: '',
            JoinType: '',
            MemberType: ''
        };


        $scope.saveInvite = function (items) {
            var isValidModel = true;
            if (isValidModel) {
                $scope._invite.InviteeEmail.push({ 'text': items.Email });
                $scope._invite.JoinType = items.Type;
                $scope._invite.OrganizationId = _orgId; 
                API.post('/Invitation/orgsendinvitation', JSON.stringify($scope._invite)).then(function (data) {
                    $scope.textSearch();
                });
            };
        }



    }]);


})(angular.module('SearchModule', []));