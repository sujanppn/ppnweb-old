(function (module) {
    module.controller('OrganizationSubOrgCtrl', ['$scope', 'API', 'FileReaderJS', '$upload', '$location', '$window', '$timeout',
    function ($scope, API, FileReaderJS, $upload, $location, $window, $timeout) {
        $window.document.title = "Organization Setup";
        var path = $location.search();
        var _orgId = 0;
        if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
            _orgId = localStorage['_OrgId'];
        }

        var _sportsID = 0;
        $scope._sportsName = '';
        if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
            _sportsID = parseInt(localStorage._OrgSportsId);
            $scope._sportsName = localStorage._OrgSportsName;
        }
        var roleList = JSON.parse(localStorage['_Roles'])['ROLELIST'];
        var currentOrg = angular.copy(global.getMatchedPropertyByProperty(roleList, 'OrganizationId', parseInt(localStorage['_OrgId']), null));

        $scope.Title = "Child  Organization Of " + ' "' + currentOrg.OrganizationName + '"';
        $scope.orgLogo = '';
        $scope._organizationSubOrgListModl = {
            ListOfSubOrganization: [],
            OrgTypes: [],
            TimezoneList: [],
            Sports: [],
            Countries: [],
            ParentablesList: [],
        };
        $scope._orgInfo = {
            OrganizationId: 0,
            OrganizationName: '',
            OrganizationTypeId: '',
            ProfilePhoto: '',
            EmailAddress: '',
            TaxID: '',
            SportsId: '',
            StreetNumber: '',
            StreetAdderss: '',
            Zip: '',
            City: '',
            StateId: '',
            CountryId: '',
            PhoneNumber: '',
            Website: '',
            GoverningOrganization: '',
            League: '',
            PrimaryColor: '#00ccff',
            SecondaryColor: '#000000',
            TimeZone: '',
            SportsName: '',
            StateName: '',
            CountryName: '',
            OrganizationTypeName: '',
            TimeZoneName: '',
            ParentId: '',
        };
        var resetOrgInfoModel = function () {
            $scope._orgInfo = {
                OrganizationId: 0,
                OrganizationName: '',
                OrganizationTypeId: '',
                ProfilePhoto: '',
                EmailAddress: '',
                TaxID: '',
                SportsId: '',
                StreetNumber: '',
                StreetAdderss: '',
                Zip: '',
                City: '',
                StateId: '',
                CountryId: '',
                PhoneNumber: '',
                Website: '',
                GoverningOrganization: '',
                League: '',
                PrimaryColor: '#00ccff',
                SecondaryColor: '#000000',
                TimeZone: '',
                SportsName: '',
                StateName: '',
                CountryName: '',
                OrganizationTypeName: '',
                TimeZoneName: '',
                ParentId: '',
            };
        };
        // alert(JSON.stringify(currentOrg));

        if (currentOrg && currentOrg.ParentOrganizationId && currentOrg.ParentOrganizationId != '0') {
            $scope.isHideAddButton = false;
        } else {
            $scope.isHideAddButton = true;
        }

        var dummyOrgLogoURL = baseURL + '/Content/images/dummy-org-img.jpg';
        var GetListOfSubOrganization = function () {
            API.get('/Organization/All/' + _orgId).then(function (data) {
                angular.copy(data.Data, $scope._organizationSubOrgListModl.ListOfSubOrganization);
                getOrgHeirarchy();
            });
        };// GetListOfSubOrganization();
        setTimeout(function () {
            $scope.childOrgGridOptions = {
                dataSource: {
                    transport: {
                        read: function (e) {
                            var dir = "asc";
                            var field = "";
                            if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                                field = e.data.sort[0].field;
                                dir = e.data.sort[0].dir;
                            }
                            API.get('/Organization/All/' + _orgId, true).then(function (data) {
                                if (data !== undefined && data !== null) {
                                    e.success(data["Data"]);
                                    angular.copy(data.Data, $scope._organizationSubOrgListModl.ListOfSubOrganization);
                                    getOrgHeirarchy();
                                }
                                else {
                                    e.success([]);
                                }
                            }, function (err) {
                                console.log(err);
                                e.success([]);
                            });
                        }
                    },
                    // pageSize: 25,
                    serverPaging: false,
                    serverSorting: false
                },
                rowTemplate: kendo.template($("#childOrgGridRowTemplate").html()),
                sortable: true,
                pageable: {
                    // pageSize: 25,
                    // pageSizes: [25, 50, 75, 100],
                    refresh: true,
                    messages: {
                        itemsPerPage: ""
                    }
                },
                columns: [
                 {
                     title: "Organization",
                     field: "OrganizationName",
                     width: 100
                 },
                  {
                      title: "Parent Organization",
                      field: "ParentOrganizationName",
                      width: 170
                  }
                 , {
                     title: "Phone Number",
                     field: "PhoneNumber",
                     width: 50
                 },
                {
                    title: "Address",
                    field: "City",
                    width: 100
                },
                 {
                     title: "Email Address",
                     field: "EmailAddress",
                     width: 100
                 },
                {
                    title: "Website",
                    field: "Website",
                    width: 90
                },
                {
                    title: "Action",
                    width: 60
                }
                ]
            };
        });
        var parentableListForAdd = function () {
            var parentableForAddList = [];
            angular.forEach($scope._organizationSubOrgListModl.ListOfSubOrganization, function (item, key) {
                var obj = {};
                obj.Id = item.OrganizationId;
                obj.Value = item.OrganizationName;
                parentableForAddList.push(obj);
            });
            $scope._organizationSubOrgListModl.ParentablesList = [];
            $scope._organizationSubOrgListModl.ParentablesList = parentableForAddList;
            $scope._orgInfo.ParentId = $scope._organizationSubOrgListModl.ParentablesList[0].Id;
        };
        $scope.showSave = false;
        $scope.addSubOrgSlider = function () {
            var redirect = '/orgsetupwizard' + '?child=' + 'true';
            $location.url(redirect);

        };
        var validateOrgInfoSetup = function () {
            var isValid = true;
            if (!$scope._orgInfo.OrganizationName) {
                isValid = false;
            }
            if (!$scope._orgInfo.OrganizationTypeId) {
                isValid = false;
            }
            if (!$scope._orgInfo.SportsId) {
                isValid = false;
            }
            return isValid;
        }

        var validateOrgAddressSetup = function () {
            var isValid = true;
            if (!$scope._orgInfo.EmailAddress) {
                isValid = false;
            }
            if (!$scope._orgInfo.StreetAdderss) {
                isValid = false;
            }
            if (!$scope._orgInfo.City) {
                isValid = false;
            }
            if (!$scope._orgInfo.CountryId) {
                isValid = false;
            }
            if (!$scope._orgInfo.Zip) {
                isValid = false;
            }
            return isValid;
        }





        var getOrganizationLookup = function (isInit) {
            API.get('/CommonLookup/GetGeneralLookupJSON/ORGANIZATIONTYPE').then(function (data) {
                if (data !== null && data !== undefined) {
                    $scope._organizationSubOrgListModl.OrgTypes = data.ORGANIZATIONTYPE;
                    if (isInit && $scope._organizationSubOrgListModl.OrgTypes.length > 0) {
                        $scope._orgInfo.OrganizationTypeId = $scope._organizationSubOrgListModl.OrgTypes[0].Id;
                    }
                }
            });
        };
        var getTimezoneLookup = function (isInit) {
            API.get('/CommonLookup/GetGeneralLookupJSON/PPNTIMEZONE').then(function (data) {
                if (data) {
                    $scope._organizationSubOrgListModl.TimezoneList = data.PPNTIMEZONE;
                }
            });
        };
        var getSportsType = function (isInit) {
            API.get('/SportsType').then(function (data) {
                $scope._organizationSubOrgListModl.Sports = data;
                if (isInit) {
                    $scope._orgInfo.SportsId = ($scope._organizationSubOrgListModl.Sports.length > 0) ? $scope._organizationSubOrgListModl.Sports[0].Id : '';
                    $scope._orgInfo.SportsId = _sportsID;
                }
            });
        };
        var getCountries = function (isInit) {
            API.get("/Values/GetCountry").then(function (data) {
                $scope._organizationSubOrgListModl.Countries = data;
                if (isInit) {
                    $scope._orgInfo.CountryId = $scope._organizationSubOrgListModl.Countries[0].Id;
                    $scope.OnCountryChange(true);
                }
            });
        };
        $scope.OnCountryChange = function (isInit) {
            if ($scope._orgInfo.CountryId === undefined) {
                return;
            }
            API.get("/Values/GetState/" + $scope._orgInfo.CountryId).then(function (data) {
                $scope._organizationSubOrgListModl.States = data;
                if (isInit) {
                    $scope._orgInfo.StateId = ($scope._organizationSubOrgListModl.States.length > 0) ? $scope._organizationSubOrgListModl.States[0].Id : '';
                }
            });
        };
        var getParentablesList = function (item) {
            $scope._organizationSubOrgListModl.ParentablesList = [];
            API.get("/organization/ParentLookup/" + _orgId + '/' + item.OrganizationId).then(function (data) {
                if (data && data.Data.length > 0) {
                    $scope._organizationSubOrgListModl.ParentablesList = data.Data;
                    if (item.OrganizationId == 0) {
                        $scope._orgInfo.ParentId = $scope._organizationSubOrgListModl.ParentablesList[0].Id;
                    } else {
                        $scope._orgInfo.ParentId = item.ParentId;
                    }
                }
            });
        };
        $scope.OpenOrgLogoUploadSlider = function () {
            $scope.orgLogoModel.Img = '';
            $scope.orgLogoModel.CroppedImage = ' ';
            global.slideModalShow('#organizationImageLogoInSubOrgSlider', '.page-header', 'S');
            $("#fileInput").replaceWith($("#fileInput").val('').clone(true));
        };
        $scope.organizationImageLogoInSubOrgSliderCloseBtn = function () {
            global.slideModalShow('#organizationImageLogoInSubOrgSlider', '.page-header', 'L');
            $('#organizationImageLogoInSubOrgSlider.popupSlide').removeAttr('size');
        };
        // Organization logo upload
        $scope.orgLogoModel = {
            Img: '',
            CroppedImage: '',
        };
        $scope.uploadImage = function () {
            if ($scope.orgLogoModel.CroppedImage != '') {
                $scope.orgLogo2 = $scope.orgLogoModel.CroppedImage;
                $scope.organizationImageLogoInSubOrgSliderCloseBtn();
            }
        }
        $('input[type=file]#fileInput').on('change', function (evt) {
            var file = evt.currentTarget.files[0];
            if (window.FileReader) {
                var reader = new FileReader();
                reader.onload = function (evt) {
                    $scope.$apply(function ($scope) {
                        $scope.orgLogoModel.Img = evt.target.result;
                    });
                };
                reader.readAsDataURL(file);
            }
            else {
                //For safari and lower browsers
                FileReaderJS.convertToBase64String($upload, file, $scope, 'img');
            }
        });
        // Organization logo upload
        $scope.saveOrgInfo = function () {
            var updateStorage = function () {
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
            if ($scope.orgLogo2 && $scope.orgLogo2.length > 500) {
                $scope._orgInfo.ProfilePhoto = $scope.orgLogo2.substring($scope.orgLogo2.indexOf('base64') + 7);
            }
            else {
                $scope._orgInfo.ProfilePhoto = '';
            }
            $scope._orgInfo.PPNDomain = "ppnsports_" + (new Date).getTime().toString();
            API.post('/organization/saveinfo', JSON.stringify($scope._orgInfo)).then(function (data) {
                GetListOfSubOrganization();
                resetOrgInfoModel();
                $scope.organizationAddEditSubOrgSliderCloseBtn();
                updateStorage();
            });
        };
        $scope.editOrganizationSubOrg = function (item) {
            getCountries(true);
            getSportsType(true);
            getOrganizationLookup();
            getTimezoneLookup();
            var data = global.getMatchedListByProperty($scope._organizationSubOrgListModl.ListOfSubOrganization, 'OrganizationId', item.OrganizationId);
            $scope._orgInfo = {};
            $scope._orgInfo = data[0];
            if ($scope._orgInfo.ProfilePhoto != null & $scope._orgInfo.ProfilePhoto != '') {
                //$scope.orgLogo = $scope._orgInfo.ProfilePhoto + '?d=' + (new Date()).getMilliseconds();
                //$scope.orgLogo = $scope._orgInfo.ProfilePhoto;
                $scope.orgLogo2 = $scope._orgInfo.ProfilePhoto + '?d=' + (new Date()).getMilliseconds();
            } else {
                //$scope.orgLog = dummyOrgLogoURL;
                $scope.orgLogo2 = dummyOrgLogoURL;
            }
            getParentablesList(item);
            global.slideModalShow('#organizationAddEditSubOrgSlider', '.page-header', 'L');
        }
        $scope.organizationAddEditSubOrgSliderCloseBtn = function () {
            global.slideModalShow('#organizationAddEditSubOrgSlider', '.page-header', 'L');
            $('#organizationAddEditSubOrgSlider.popupSlide').removeAttr('size');
        };
        $scope.organizationAddEditSubOrgSliderCompExp = function () {
            global.slideModalMinMax('#organizationAddEditSubOrgSlider', '.page-header', 'L');
        };

        $scope.subOrgSetupWizardSliderCloseBtn = function () {
            global.slideModalShow('#subOrgSetupWizardSlider', '.page-header', 'L');
            $('#subOrgSetupWizardSlider.popupSlide').removeAttr('size');
            $('.reg-wiz-tab-panel').css({ 'display': 'none' });
            $('.reg-wiz-tab-panel:first-child').css({ 'display': 'block' });

        };
        $scope.subOrgSetupWizardSliderCompExp = function () {
            global.slideModalMinMax('#subOrgSetupWizardSlider', '.page-header', 'L');
        };


        $scope.viewStyle = ["List", "Hierarchy"];
        $scope.viewModel = $scope.viewStyle[0];
        $scope.styles = ["Auto", "Vertical", "Horizontal", "Matrix"];
        $scope.printStyle = 'Matrix';
        $scope.styleVal = 3;
        var options = {};
        var items = [];
        var getOrgHeirarchy = function () {
            if ($scope._organizationSubOrgListModl && $scope._organizationSubOrgListModl.ListOfSubOrganization.length > 0) {
                var orgManagementArray = [];
                orgManagementArray = $scope._organizationSubOrgListModl.ListOfSubOrganization;
                angular.forEach(orgManagementArray, function (item, itemIndex) {
                    if (item.ParentId == null || item.ParentId == 0) {
                        var obj = new primitives.orgdiagram.ItemConfig({
                            id: item.OrganizationId,
                            parent: 0,
                            title: item.OrganizationName,
                            //description: item.ReporterDesignation,
                            homephone: item.PhoneNumber,
                            city: item.City,
                            email: item.EmailAddress,
                            itemTitleColor: primitives.common.Colors.RoyalBlue
                        });
                        items.push(obj);
                    } else {
                        var obj = new primitives.orgdiagram.ItemConfig({
                            id: item.OrganizationId,
                            parent: item.ParentId,
                            title: item.OrganizationName,
                            //description: item.ReporterDesignation,
                            homephone: item.PhoneNumber,
                            city: item.City,
                            email: item.EmailAddress,
                            itemTitleColor: primitives.common.Colors.RoyalBlue
                        });
                        items.push(obj);
                    }
                })
                $('.orgdiagram').removeAttr('tabIndex');
            }
        };
        options.items = items;
        options.hasSelectorCheckbox = primitives.common.Enabled.False;
        options.highlightItem = null;
        options.onHighlightChanging = function (e, data) {
            data.cancel = true; /* cancel folloing onHighlightChanged event */
        };
        options.cursorItem = null;
        options.onCursorChanging = function (e, data) {
            data.cancel = true; /* cancel folloing onCursorChanged event */
        };
        options.onMouseClick = function (e, data) {
            console.log(e.toElement.className);
            if (data.context.parent == 0) {
                return;
            }


            if (e.toElement.className == 'openSlider' || e.toElement.className == 'fa fa-fw fa-pencil') {
                var item = {};
                item.ParentId = data.context.parent;
                item.OrganizationId = data.context.id;
                $scope.editOrganizationSubOrg(item);
            }
        };
        options.pageFitMode = 4;
        options.orientationType = 0;
        options.verticalAlingment = 2;
        options.horizontalAlignment = 1;
        options.selectionPathMode = 1;
        options.leavesPlacementType = 3;
        options.childrenPlacementType = $scope.styleVal;
        options.normalLevelShift = 20;
        options.normalItemsInterval = 20;
        options.lineLevelShift = 2;
        options.labelOrientation = 2;
        options.labelPlacement = 3;
        options.templates = [getContactTemplate()];
        options.defaultTemplateName = "contactTemplate";
        $scope.myOptions = options;
        function getContactTemplate() {
            var result = new primitives.orgdiagram.TemplateConfig();
            result.name = "contactTemplate";
            result.itemSize = new primitives.common.Size(180, 150);
            result.minimizedItemSize = new primitives.common.Size(5, 5);
            result.minimizedItemCornerRadius = 5;
            result.highlightPadding = new primitives.common.Thickness(2, 2, 2, 2);
            var itemTemplate = jQuery(
              '<div class="bp-item bp-corner-all bt-item-frame">'
                + '<div name="titleBackground" class="bp-item bp-corner-all bp-title-frame" style="top: 2px; left: 2px; width: 98%; height: 20px;border-bottom:1px solid #ccc">'
                    + '<div name="title" class="bp-item bp-title" style="top: 3px; left: 6px; width: 100%; height: 18px;line-height:15px;text-transform:uppercase;" >{{itemConfig.title}}</div>'
                + '</div>'
                + '<div name="description" class="bp-item info" style="top:30px; left: 5px; width: 95%; height: 18px; font-size: 13px;"><i class="fa fa-fw fa-user" aria-hidden="true"></i>{{itemConfig.title}}</div><br/>'
                + '<div name="description" class="bp-item info" style="top:50px; left: 5px; width: 95%; height: 18px; font-size: 13px;"><i class="fa fa-fw fa-phone" aria-hidden="true"></i>{{itemConfig.homephone}}</div><br/>'
                + '<div name="description" class="bp-item info" style="top:70px; left: 5px; width: 95%; height: 18px; font-size: 13px;"><i class="fa fa-fw fa-building" aria-hidden="true"></i>{{itemConfig.city}}</div><br/>'
                + '<div name="description" class="bp-item info" style="top:90px; left: 5px; width: 95%; height: 18px; font-size: 13px;"><i class="fa fa-fw fa-fw fa-envelope-o"></i>{{itemConfig.email}}</div><br/>'
                 + '<div name="description"  class="bp-item info" style="display:block; width: 100%; bottom: 5px; height: 18px;text-align: center; font-size: 13px;" ng-show="isHideAddButton"><i class="fa fa-fw fa-pencil" aria-hidden="true"><span class="openSlider"> Edit </span></i></div><br/>'
            + '</div>'
            ).css({
                width: result.itemSize.width + "px",
                height: result.itemSize.height + "px"
            }).addClass("bp-item bp-corner-all bt-item-frame");
            result.itemTemplate = itemTemplate.wrap('<div>').parent().html();
            return result;
        }
    }]);
})(angular.module('AdminCoachModuleSPA'));