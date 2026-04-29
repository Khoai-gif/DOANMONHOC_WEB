using System;
using System.ComponentModel;
using System.ComponentModel.DataAnnotations;

namespace DOANMONHOC.Models
{
    [MetadataType(typeof(NhanVIEN_GiaoDien))]
    public partial class NHANVIEN { }

    public class NhanVIEN_GiaoDien
    {
        [DisplayName("Mã số NV")]
        public string MANV { get; set; }

        [DisplayName("Họ và Tên")]
        public string HOTEN { get; set; }

        [DisplayName("Giới Tính")]
        public string GIOITINH { get; set; }

        [DisplayName("Ngày Sinh")]
        [DisplayFormat(DataFormatString = "{0:dd/MM/yyyy}", ApplyFormatInEditMode = true)]
        public Nullable<System.DateTime> NGAYSINH { get; set; }

        [DisplayName("Số Điện Thoại")]
        public string SDT { get; set; }

        [DisplayName("Email")]
        public string EMAIL { get; set; }

        [DisplayName("Địa Chỉ")]
        public string DIACHI { get; set; }

        [DisplayName("Mã Phòng")]
        public string MAPB { get; set; }

        [DisplayName("Mã Chức Vụ")]
        public string MACV { get; set; }

        [DisplayName("Trình Độ")]
        public string TRINHDO { get; set; }

        [DisplayName("Ngày Vào Làm")]
        [DisplayFormat(DataFormatString = "{0:dd/MM/yyyy}", ApplyFormatInEditMode = true)]
        public Nullable<System.DateTime> NGAYVAOLAM { get; set; }

        [DisplayName("Lương Cơ Bản")]
        [DisplayFormat(DataFormatString = "{0:N0}", ApplyFormatInEditMode = true)]
        public Nullable<decimal> LUONGCB { get; set; }

        [DisplayName("Trạng Thái")]
        public string TRANGTHAI { get; set; }

        [DisplayName("Loại Nhân Viên")]
        public string LoaiNV { get; set; }
    }
}