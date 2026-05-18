# Hướng dẫn thêm WinPE Sergei Strelec vào Windows Boot Manager

Tài liệu này hướng dẫn cách thêm **WinPE Sergei Strelec** vào menu boot của Windows để có thể khởi động WinPE trực tiếp từ ổ cứng, song song với các Windows/VHD hiện có.

Bộ script mặc định dùng đường dẫn:

```text
F:\SSTR\strelec11x64Eng.wim
F:\SSTR\boot.sdi
```

Tên hiển thị mặc định trên boot menu:

```text
Strelec WinPE 11
```

---

## 1. Các file trong bộ script

Sau khi giải nén file ZIP, sẽ có các file:

```text
Add_WinPE_Strelec_to_BootMenu.cmd
Remove_WinPE_Strelec_from_BootMenu.cmd
Fix_Clean_Remove_Ramdisk_Options.cmd
README.txt
```

Ý nghĩa từng file:

### `Add_WinPE_Strelec_to_BootMenu.cmd`

Dùng để thêm WinPE vào Windows Boot Manager.

### `Remove_WinPE_Strelec_from_BootMenu.cmd`

Dùng để xóa WinPE khỏi Windows Boot Manager.

### `Fix_Clean_Remove_Ramdisk_Options.cmd`

Chỉ dùng khi boot menu bị lỗi hoặc còn hiện dòng:

```text
Ramdisk options
```

Sau khi chạy file Fix, cần chạy lại file Add.

---

## 2. Chuẩn bị thư mục WinPE

Giải nén hoặc copy thư mục `SSTR` từ bộ Sergei Strelec vào ổ cứng.

Ví dụ mặc định:

```text
F:\SSTR
```

Trong thư mục này cần có ít nhất các file:

```text
F:\SSTR\strelec11x64Eng.wim
F:\SSTR\boot.sdi
```

Nếu dùng bản WinPE 10 thì file WIM có thể là:

```text
F:\SSTR\strelec10x64Eng.wim
```

---

## 3. Cách thêm WinPE vào boot menu

Chuột phải vào file:

```text
Add_WinPE_Strelec_to_BootMenu.cmd
```

chọn:

```text
Run as administrator
```

Script sẽ tự động:

```text
1. Backup BCD hiện tại
2. Xóa entry WinPE cũ nếu có
3. Xóa RAMDisk helper cũ nếu có
4. Tạo RAMDisk helper mới
5. Đặt tên RAMDisk helper trùng với tên WinPE để tránh hiện “Ramdisk options”
6. Tạo entry WinPE mới với GUID tự động
7. Thêm WinPE vào boot menu
8. Set thời gian chờ boot menu là 10 giây
9. Bật chế độ luôn hiện boot menu
```

Sau khi chạy xong, khởi động lại máy.

Boot menu sẽ hiện thêm dòng:

```text
Strelec WinPE 11
```

---

## 4. Cách xóa WinPE khỏi boot menu

Chuột phải vào file:

```text
Remove_WinPE_Strelec_from_BootMenu.cmd
```

chọn:

```text
Run as administrator
```

Script sẽ tự động:

```text
1. Backup BCD hiện tại
2. Tìm entry WinPE theo đường dẫn file WIM
3. Xóa entry WinPE khỏi boot menu
4. Xóa RAMDisk helper nếu không còn dùng
```

Sau khi xóa, khởi động lại máy để kiểm tra.

---

## 5. Cách đổi tên hiển thị trên boot menu

Mở file:

```text
Add_WinPE_Strelec_to_BootMenu.cmd
```

bằng Notepad.

Tìm dòng:

```bat
set "PE_NAME=Strelec WinPE 11"
```

Đổi thành tên mong muốn, ví dụ:

```bat
set "PE_NAME=WinPE Cuu Ho"
```

Hoặc:

```bat
set "PE_NAME=Sergei Strelec WinPE"
```

Sau đó mở tiếp file:

```text
Remove_WinPE_Strelec_from_BootMenu.cmd
```

và sửa dòng `PE_NAME` giống y hệt:

```bat
set "PE_NAME=WinPE Cuu Ho"
```

Tên trong file Add và Remove nên giống nhau để sau này xóa đúng entry.

---

## 6. Cách đổi sang ổ khác hoặc máy khác

Mở file:

```text
Add_WinPE_Strelec_to_BootMenu.cmd
```

Tìm 4 dòng đầu:

```bat
set "PE_DRIVE=F:"
set "PE_DIR=\SSTR"
set "PE_WIM=strelec11x64Eng.wim"
set "PE_NAME=Strelec WinPE 11"
```

### Ví dụ 1: Thư mục SSTR nằm ở `D:\SSTR`

Sửa thành:

```bat
set "PE_DRIVE=D:"
set "PE_DIR=\SSTR"
set "PE_WIM=strelec11x64Eng.wim"
set "PE_NAME=Strelec WinPE 11"
```

### Ví dụ 2: Thư mục SSTR nằm ở `E:\BootPE\SSTR`

Sửa thành:

```bat
set "PE_DRIVE=E:"
set "PE_DIR=\BootPE\SSTR"
set "PE_WIM=strelec11x64Eng.wim"
set "PE_NAME=Strelec WinPE 11"
```

### Ví dụ 3: Muốn dùng WinPE 10

Sửa thành:

```bat
set "PE_DRIVE=F:"
set "PE_DIR=\SSTR"
set "PE_WIM=strelec10x64Eng.wim"
set "PE_NAME=Strelec WinPE 10"
```

Nếu sửa các thông tin này trong file Add, nên sửa tương tự trong file Remove.

---

## 7. Khi nào dùng file Fix?

Chỉ dùng file này khi boot menu bị hiện dòng:

```text
Ramdisk options
```

hoặc muốn dọn sạch RAMDisk helper để add lại từ đầu.

Chạy file:

```text
Fix_Clean_Remove_Ramdisk_Options.cmd
```

bằng quyền Administrator.

Sau khi chạy Fix xong, cần chạy lại:

```text
Add_WinPE_Strelec_to_BootMenu.cmd
```

Không nên chạy Fix sau khi đã add thành công, trừ khi muốn dọn sạch rồi add lại.

---

## 8. Kiểm tra sau khi add

Mở CMD bằng quyền Administrator, chạy:

```bat
bcdedit
```

Entry đúng sẽ có dạng:

```text
Windows Boot Loader
-------------------
identifier              {GUID tự động}
device                  ramdisk=[F:]\SSTR\strelec11x64Eng.wim,{ramdiskoptions}
path                    \Windows\System32\Boot\winload.efi
description             Strelec WinPE 11
osdevice                ramdisk=[F:]\SSTR\strelec11x64Eng.wim,{ramdiskoptions}
systemroot              \Windows
detecthal               Yes
winpe                   Yes
```

Kiểm tra boot menu:

```bat
bcdedit /enum {bootmgr}
```

Trong `displayorder` phải có GUID của entry WinPE, nhưng không nên có:

```text
{ramdiskoptions}
```

Kiểm tra RAMDisk helper:

```bat
bcdedit /enum {ramdiskoptions}
```

Kết quả đúng nên có dạng:

```text
Setup Ramdisk Options
---------------------
identifier              {ramdiskoptions}
description             Strelec WinPE 11
ramdisksdidevice        partition=F:
ramdisksdipath          \SSTR\boot.sdi
```

Lưu ý: `description` của `{ramdiskoptions}` nên giống `PE_NAME`. Điều này giúp tránh việc boot menu hiện sai thành `Ramdisk options`.

---

## 9. Lưu ý quan trọng

Không đổi tên hoặc di chuyển thư mục `SSTR` sau khi đã add boot.

Không đổi ký tự ổ đĩa chứa WinPE. Ví dụ đã add theo `F:\SSTR` thì ổ đó cần tiếp tục là `F:`.

Nếu chọn WinPE mà không boot được, hãy kiểm tra **Secure Boot** trong BIOS/UEFI. Một số bản WinPE cứu hộ không boot được khi Secure Boot đang bật.

Luôn chạy file `.cmd` bằng:

```text
Run as administrator
```

Script sử dụng GUID động, không hardcode GUID. Mỗi lần chạy Add, Windows sẽ tự sinh GUID mới cho entry WinPE.

---

## 10. Quy trình khuyến nghị

### Thêm WinPE

```text
1. Copy SSTR vào ổ cứng, ví dụ F:\SSTR
2. Kiểm tra có strelec11x64Eng.wim và boot.sdi
3. Chạy Add_WinPE_Strelec_to_BootMenu.cmd bằng Administrator
4. Restart máy
5. Chọn Strelec WinPE 11 trong boot menu
```

### Xóa WinPE

```text
1. Chạy Remove_WinPE_Strelec_from_BootMenu.cmd bằng Administrator
2. Restart máy để kiểm tra
```

### Dọn lỗi Ramdisk options

```text
1. Chạy Fix_Clean_Remove_Ramdisk_Options.cmd bằng Administrator
2. Chạy lại Add_WinPE_Strelec_to_BootMenu.cmd bằng Administrator
3. Restart máy
```

---

## 11. Khắc phục lỗi thường gặp

### Boot menu vẫn hiện `Ramdisk options`

Chạy:

```text
Fix_Clean_Remove_Ramdisk_Options.cmd
```

sau đó chạy lại:

```text
Add_WinPE_Strelec_to_BootMenu.cmd
```

Không chạy Fix sau khi Add đã thành công.

### Entry WinPE có nhưng chọn vào không boot

Kiểm tra các điểm sau:

```text
1. File WIM còn đúng đường dẫn không
2. File boot.sdi còn đúng đường dẫn không
3. Ổ chứa SSTR có bị đổi ký tự ổ không
4. Secure Boot có đang bật không
```

### Muốn làm lại từ đầu

Chạy:

```text
Remove_WinPE_Strelec_from_BootMenu.cmd
```

Sau đó chạy lại:

```text
Add_WinPE_Strelec_to_BootMenu.cmd
```

---

## 12. Ghi chú kỹ thuật

Entry WinPE thật dùng dạng:

```text
ramdisk=[F:]\SSTR\strelec11x64Eng.wim,{ramdiskoptions}
```

Trong đó:

```text
{ramdiskoptions}
```

là helper dùng để khai báo file:

```text
\SSTR\boot.sdi
```

Không nên xóa `{ramdiskoptions}` sau khi đã Add thành công, vì WinPE cần nó để boot từ file WIM. File Fix chỉ dùng để dọn lỗi, sau đó phải chạy Add lại.

